import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/chat_models.dart';
import '../../models/local_account.dart';
import '../../models/registration_data.dart';
import '../chat_service.dart';
import '../account_repository.dart';
import 'supabase_account_repository.dart';

class SupabaseChatService implements ChatService {
  final SupabaseClient client;
  LocalAccount? _currentUser;
  AccountRepository? _accountRepository;

  SupabaseChatService({required this.client, AccountRepository? accountRepository}) 
      : _accountRepository = accountRepository;

  @override
  LocalAccount? get currentUser => _currentUser;

  @override
  AccountRepository? get accountRepository => _accountRepository;

  @override
  void setAccountRepository(AccountRepository repo) {
    _accountRepository = repo;
  }

  final _conversationsController = StreamController<List<Conversation>>.broadcast();

  @override
  Stream<List<Conversation>> get conversationsStream => _conversationsController.stream;

  RealtimeChannel? _messagesChannel;
  final Map<String, Conversation> _conversations = {};
  final Map<String, LocalAccount> _userCache = {};
  final Map<String, String> _communityUuidToSlug = {};

  @override
  List<Conversation> get conversations => _conversations.values.toList()
    ..sort((a, b) {
      final aTime = a.lastMessage?.timestamp ?? DateTime(0);
      final bTime = b.lastMessage?.timestamp ?? DateTime(0);
      return bTime.compareTo(aTime);
    });

  @override
  void setCurrentUser(LocalAccount? user) {
    if (_currentUser?.id != user?.id) {
      _currentUser = user;
      _conversations.clear();
      _userCache.clear();
      
      _messagesChannel?.unsubscribe();
      if (user != null) {
        _subscribeToMessages(user.id);
        _fetchInitialConversations(user.id);
      } else {
        _notify();
      }
    }
  }

  @override
  void clearData() {
    _currentUser = null;
    _conversations.clear();
    _userCache.clear();
    _messagesChannel?.unsubscribe();
    _messagesChannel = null;
    _notify();
  }

  void _subscribeToMessages(String userId) {
    // Unsubscribe from any existing channel
    _messagesChannel?.unsubscribe();

    // Listen to messages where I am either the sender or the recipient
    _messagesChannel = client
        .channel('user_messages:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) async {
            final newMessage = Message.fromJson(payload.newRecord);
            final isCommunity = payload.newRecord['is_community_message'] == true;
            
            // Only process if it's a community message (broadcast) OR involves the current user
            if (isCommunity || newMessage.senderId == userId || newMessage.recipientId == userId) {
              await _handleIncomingMessage(newMessage, isCommunity: isCommunity);
            }
          },
        )
        .subscribe();
  }

  Future<void> _fetchInitialConversations(String userId) async {
    try {
      // 1. Fetch communities user is a member of
      final membershipResponse = await client
          .from('community_members')
          .select('community_id, communities(name, slug, description, topics)')
          .eq('user_id', userId);
      
      final joinedCommunities = membershipResponse as List;
      final joinedUuidToSlug = <String, String>{};
      
      for (final m in joinedCommunities) {
        final community = m['communities'] as Map<String, dynamic>;
        final uuid = m['community_id'] as String;
        final slug = community['slug'] as String;
        joinedUuidToSlug[uuid] = 'c/$slug';
        _communityUuidToSlug[uuid] = 'c/$slug';
        
        if (!_conversations.containsKey('c/$slug')) {
          _conversations['c/$slug'] = Conversation(
            userId: 'c/$slug',
            userName: community['name'],
            userRole: 'Community',
            messages: [],
            description: community['description'],
            topics: List<String>.from(community['topics'] ?? []),
          );
        }
      }

      // 2. Fetch messages
      final joinedUuids = joinedUuidToSlug.keys.toList();
      var query = client.from('messages').select();
      
      if (joinedUuids.isNotEmpty) {
        query = query.or('sender_id.eq.$userId,recipient_id.eq.$userId,recipient_id.in.(${joinedUuids.map((id) => '"$id"').join(",")})');
      } else {
        query = query.or('sender_id.eq.$userId,recipient_id.eq.$userId');
      }

      final response = await query.order('created_at', ascending: false);
      final messages = (response as List).map((m) => Message.fromJson(m)).toList();
      
      for (var i = 0; i < messages.length; i++) {
        final msg = messages[i];
        final rawMsg = response[i] as Map<String, dynamic>;
        final isCommunity = rawMsg['is_community_message'] == true;
        
        String otherUserId;
        if (isCommunity) {
          otherUserId = joinedUuidToSlug[msg.recipientId] ?? msg.recipientId;
        } else {
          otherUserId = msg.senderId == userId ? msg.recipientId : msg.senderId;
        }
        
        if (!_conversations.containsKey(otherUserId)) {
          if (isCommunity) {
             // If we don't have it, we might need to fetch community metadata
             // For now skip or handle minimally
             continue;
          }
          final otherUser = await _getOrFetchUser(otherUserId);
          _conversations[otherUserId] = Conversation(
            userId: otherUserId,
            userName: otherUser != null ? '${otherUser.firstName} ${otherUser.lastName}' : 'User',
            userRole: _getRoleString(otherUser),
            messages: [],
          );
        }
        
        final conv = _conversations[otherUserId]!;
        if (!conv.messages.any((m) => m.id == msg.id)) {
          final updatedMessages = [...conv.messages, msg]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
          _conversations[otherUserId] = Conversation(
            userId: conv.userId,
            userName: conv.userName,
            userRole: conv.userRole,
            messages: updatedMessages,
            unreadCount: conv.unreadCount,
            description: conv.description,
            topics: conv.topics,
          );
        }
      }
      
      _notify();
    } catch (e) {
      // log error
    }
  }

  Future<void> _handleIncomingMessage(Message msg, {bool isCommunity = false}) async {
    final myId = _currentUser?.id;
    if (myId == null) return;
    
    String otherUserId;
    if (isCommunity) {
      if (_communityUuidToSlug.containsKey(msg.recipientId)) {
        otherUserId = _communityUuidToSlug[msg.recipientId]!;
      } else {
        // Fetch community slug if not cached
        try {
          final community = await client
              .from('communities')
              .select('name, slug, description, topics')
              .eq('id', msg.recipientId)
              .single();
          
          final slug = 'c/${community['slug']}';
          _communityUuidToSlug[msg.recipientId] = slug;
          otherUserId = slug;
          
          if (!_conversations.containsKey(slug)) {
            _conversations[slug] = Conversation(
              userId: slug,
              userName: community['name'],
              userRole: 'Community',
              messages: [],
              description: community['description'],
              topics: List<String>.from(community['topics'] ?? []),
            );
          }
        } catch (e) {
          return; // Could not find community
        }
      }
    } else {
      otherUserId = msg.senderId == myId ? msg.recipientId : msg.senderId;
    }

    if (!_conversations.containsKey(otherUserId)) {
      final otherUser = await _getOrFetchUser(otherUserId);
      _conversations[otherUserId] = Conversation(
        userId: otherUserId,
        userName: otherUser != null ? '${otherUser.firstName} ${otherUser.lastName}' : 'User',
        userRole: _getRoleString(otherUser),
        messages: [],
      );
    }

    final conv = _conversations[otherUserId]!;
    
    if (conv.messages.any((m) => m.id == msg.id)) return;

    final updatedMessages = [msg, ...conv.messages]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    _conversations[otherUserId] = Conversation(
      userId: conv.userId,
      userName: conv.userName,
      userRole: conv.userRole,
      messages: updatedMessages,
      unreadCount: msg.senderId == myId ? conv.unreadCount : conv.unreadCount + 1,
      description: conv.description,
      topics: conv.topics,
    );
    
    _notify();
  }

  Future<LocalAccount?> _getOrFetchUser(String userId) async {
    if (_userCache.containsKey(userId)) return _userCache[userId];
    
    try {
      final profile = await client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (profile == null) return null;
      
      final account = SupabaseAccountRepository.hydrateAccountFromRows(
        profile: profile,
        roleRows: [], // Minimal hydration for UI display
      );
      
      _userCache[userId] = account;
      return account;
    } catch (e) {
      return null;
    }
  }

  String _getRoleString(LocalAccount? user) {
    if (user == null) return '';
    if (user.roles.contains(AccountRole.fitter)) return 'Bicycle Fitter';
    if (user.roles.contains(AccountRole.cyclist)) return 'Cyclist';
    if (user.roles.contains(AccountRole.aspirant)) return 'Aspirant';
    return '';
  }

  @override
  Future<void> startConversation(String userId, String userName, String userRole, {String? description, List<String>? topics}) async {
    if (userRole == 'Community') {
      final myId = _currentUser?.id;
      if (myId == null) return;

      final slug = userId.startsWith('c/') ? userId.substring(2) : userId;

      try {
        // Check if community already exists
        final existing = await client.from('communities').select('id').eq('slug', slug).maybeSingle();
        String communityId;

        if (existing == null) {
          final communityData = {
            'name': userName,
            'slug': slug,
            'description': description,
            'topics': topics,
            'creator_id': myId,
          };
          final response = await client.from('communities').insert(communityData).select().single();
          communityId = response['id'];
        } else {
          communityId = existing['id'];
        }

        // Add user as member if not already
        final membership = await client.from('community_members')
            .select()
            .eq('community_id', communityId)
            .eq('user_id', myId)
            .maybeSingle();
        
        if (membership == null) {
          await client.from('community_members').insert({
            'community_id': communityId,
            'user_id': myId,
            'role': 'member',
          });
        }

        if (!_conversations.containsKey(userId)) {
          _conversations[userId] = Conversation(
            userId: userId,
            userName: userName,
            userRole: userRole,
            messages: [],
            description: description,
            topics: topics ?? [],
          );
        }
        _notify();
      } catch (e) {
        // Fallback for UI if DB fails
        if (!_conversations.containsKey(userId)) {
          _conversations[userId] = Conversation(
            userId: userId,
            userName: userName,
            userRole: userRole,
            messages: [],
            description: description,
            topics: topics ?? [],
          );
          _notify();
        }
      }
    } else {
      if (!_conversations.containsKey(userId)) {
        _conversations[userId] = Conversation(
          userId: userId,
          userName: userName,
          userRole: userRole,
          messages: [],
          description: description,
          topics: topics ?? [],
        );
        _notify();
      }
    }
  }

  @override
  Future<void> joinCommunity(String communityId) async {
    final myId = _currentUser?.id;
    if (myId == null) return;

    try {
      // First find the UUID of the community by its slug/userId
      final slug = communityId.startsWith('c/') ? communityId.substring(2) : communityId;
      final community = await client.from('communities').select('id').eq('slug', slug).single();

      await client.from('community_members').insert({
        'community_id': community['id'],
        'user_id': myId,
        'role': 'member',
      });
      _notify();
    } catch (e) {
      // Handle error
    }
  }

  @override
  bool conversationExists(String userId) => _conversations.containsKey(userId);

  @override
  Future<void> sendMessage(String recipientId, String text, {
    String type = 'text',
    String? userName,
    String? userRole,
  }) async {
    final myId = _currentUser?.id;
    if (myId == null) return;

    final isCommunity = recipientId.startsWith('c/');
    String actualRecipientId = recipientId;
    
    if (isCommunity) {
      final slug = recipientId.substring(2);
      final community = await client.from('communities').select('id').eq('slug', slug).single();
      actualRecipientId = community['id'];
      _communityUuidToSlug[actualRecipientId] = recipientId;
    }

    final msgData = {
      'sender_id': myId,
      'recipient_id': actualRecipientId,
      'content': text,
      'type': type,
      'is_community_message': isCommunity,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final response = await client.from('messages').insert(msgData).select().single();
      final sentMsg = Message.fromJson(response);
      
      await _handleIncomingMessage(sentMsg, isCommunity: isCommunity);
    } catch (e) {
      // Handle send failure
    }
  }

  @override
  void markAsRead(String userId) {
    final conv = _conversations[userId];
    if (conv == null || conv.unreadCount == 0) return;

    _conversations[userId] = Conversation(
      userId: conv.userId,
      userName: conv.userName,
      userRole: conv.userRole,
      messages: conv.messages,
      unreadCount: 0,
      description: conv.description,
      topics: conv.topics,
    );
    
    _notify();
  }

  void _notify() {
    if (!_conversationsController.isClosed) {
      _conversationsController.add(conversations);
    }
  }
}
