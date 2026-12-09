import 'dart:async';
import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../community_service.dart';
import '../../models/chat_models.dart';

class SupabaseCommunityService implements CommunityService {
  final SupabaseClient client;

  SupabaseCommunityService(this.client);

  @override
  Future<List<Post>> getPosts(String communityId, {String filter = 'Hot'}) async {
    final user = client.auth.currentUser;
    final slug = communityId.startsWith('c/') ? communityId.substring(2) : communityId;

    final query = client
        .from('posts')
        .select('*, profiles(first_name, last_name), communities!inner(slug, name), post_votes(user_id, vote_type)')
        .eq('communities.slug', slug)
        .order(filter == 'New' ? 'created_at' : (filter == 'Top' ? 'upvotes_count' : 'created_at'), ascending: false);
    
    final response = await query;
    return (response as List).map((p) => Post.fromSupabase(p, currentUserId: user?.id)).toList();
  }

  @override
  Stream<List<Post>> getPostsStream(String communityId) {
    final user = client.auth.currentUser;
    final slug = communityId.startsWith('c/') ? communityId.substring(2) : communityId;
    
    // We'll use a broadcast stream that combines initial fetch with real-time updates
    final controller = StreamController<List<Post>>.broadcast();
    
    _fetchAndEmitPosts(slug, controller, user?.id);

    final channel = client
        .channel('posts:$slug')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'posts',
          callback: (payload) {
            _fetchAndEmitPosts(slug, controller, user?.id);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'post_votes',
          callback: (payload) {
             _fetchAndEmitPosts(slug, controller, user?.id);
          },
        )
        .subscribe();

    controller.onCancel = () {
      channel.unsubscribe();
      controller.close();
    };

    return controller.stream;
  }

  Future<void> _fetchAndEmitPosts(String slug, StreamController<List<Post>> controller, String? userId) async {
    try {
      final posts = await getPosts('c/$slug');
      if (!controller.isClosed) {
        controller.add(posts);
      }
    } catch (e) {
      // log error
    }
  }

  @override
  Future<List<Post>> getHomeFeed({String filter = 'Hot'}) async {
    final user = client.auth.currentUser;
    if (user == null) return [];

    // Get communities the user has joined
    final joinedResponse = await client
        .from('community_members')
        .select('community_id')
        .eq('user_id', user.id);
    
    final joinedIds = (joinedResponse as List).map((m) => m['community_id']).toList();
    if (joinedIds.isEmpty) return [];

    final response = await client
        .from('posts')
        .select('*, profiles(first_name, last_name), communities!inner(slug, name), post_votes(user_id, vote_type)')
        .filter('community_id', 'in', joinedIds)
        .order(filter == 'New' ? 'created_at' : (filter == 'Top' ? 'upvotes_count' : 'created_at'), ascending: false);

    return (response as List).map((p) => Post.fromSupabase(p, currentUserId: user.id)).toList();
  }

  @override
  Future<void> createPost(String communityId, String title, {String? content, String? imageUrl}) async {
    final user = client.auth.currentUser;
    if (user == null) return;

    // Resolve community UUID
    final community = await client.from('communities').select('id').eq('slug', communityId.startsWith('c/') ? communityId.substring(2) : communityId).single();

    await client.from('posts').insert({
      'community_id': community['id'],
      'author_id': user.id,
      'title': title,
      'content': content,
      'image_url': imageUrl,
    });
  }

  @override
  Future<void> votePost(String postId, int voteType) async {
    final user = client.auth.currentUser;
    if (user == null) return;

    if (voteType == 0) {
      await client.from('post_votes').delete().match({
        'post_id': postId,
        'user_id': user.id,
      });
    } else {
      await client.from('post_votes').upsert({
        'post_id': postId,
        'user_id': user.id,
        'vote_type': voteType,
      });
    }
  }

  @override
  Future<String> uploadImage(String path, List<int> bytes) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.split('/').last}';
    final fullPath = 'post-images/$fileName';

    await client.storage.from('community-assets').uploadBinary(
          fullPath,
          Uint8List.fromList(bytes),
          fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
        );

    final publicUrl = client.storage.from('community-assets').getPublicUrl(fullPath);
    return publicUrl;
  }

  @override
  Future<List<Post>> searchPosts(String query) async {
    final response = await client
        .from('posts')
        .select('*, profiles(first_name, last_name), communities!inner(slug, name)')
        .or('title.ilike.%$query%,content.ilike.%$query%')
        .order('created_at', ascending: false)
        .limit(20);
    
    return (response as List).map((p) => Post.fromSupabase(p)).toList();
  }

  @override
  Future<List<Conversation>> searchCommunities(String query) async {
    final response = await client
        .from('communities')
        .select()
        .or('name.ilike.%$query%,slug.ilike.%$query%,description.ilike.%$query%')
        .limit(20);
    
    return (response as List).map((c) => Conversation(
      userId: 'c/${c['slug']}',
      userName: c['name'],
      userRole: 'Community',
      messages: [],
      description: c['description'],
      topics: List<String>.from(c['topics'] ?? []),
    )).toList();
  }

  @override
  Future<void> reportPost(String postId, String reason) async {
    final user = client.auth.currentUser;
    await client.from('post_reports').insert({
      'post_id': postId,
      'reporter_id': user?.id,
      'reason': reason,
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
