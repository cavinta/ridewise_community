import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/chat_models.dart';

class Post {
  final String id;
  final String communityId;
  final String? communityName;
  final String? communitySlug;
  final String authorId;
  final String authorName;
  final String title;
  final String? content;
  final String? imageUrl;
  final int upvotes;
  final int comments;
  final int? myVote;
  final DateTime createdAt;

  Post({
    required this.id,
    required this.communityId,
    this.communityName,
    this.communitySlug,
    required this.authorId,
    required this.authorName,
    required this.title,
    this.content,
    this.imageUrl,
    this.upvotes = 0,
    this.comments = 0,
    this.myVote,
    required this.createdAt,
  });

  factory Post.fromSupabase(Map<String, dynamic> data, {String? currentUserId}) {
    final author = data['profiles'] as Map<String, dynamic>?;
    final community = data['communities'] as Map<String, dynamic>?;
    
    int? myVote;
    final votes = data['post_votes'] as List?;
    if (votes != null && votes.isNotEmpty && currentUserId != null) {
      myVote = votes.firstWhere(
        (v) => v['user_id'] == currentUserId,
        orElse: () => {'vote_type': 0},
      )['vote_type'];
    }

    return Post(
      id: data['id'],
      communityId: data['community_id'],
      communityName: community != null ? community['name'] : data['community_name'],
      communitySlug: community != null ? community['slug'] : data['community_slug'],
      authorId: data['author_id'],
      authorName: author != null 
          ? '${author['first_name']} ${author['last_name']}' 
          : (data['author_name'] ?? 'Unknown'),
      title: data['title'],
      content: data['content'],
      imageUrl: data['image_url'],
      upvotes: data['upvotes_count'] ?? 0,
      comments: data['comments_count'] ?? 0,
      myVote: myVote,
      createdAt: DateTime.parse(data['created_at']),
    );
  }

  Post copyWith({
    int? upvotes,
    int? comments,
    int? myVote,
  }) {
    return Post(
      id: id,
      communityId: communityId,
      communityName: communityName,
      communitySlug: communitySlug,
      authorId: authorId,
      authorName: authorName,
      title: title,
      content: content,
      imageUrl: imageUrl,
      upvotes: upvotes ?? this.upvotes,
      comments: comments ?? this.comments,
      myVote: myVote ?? this.myVote,
      createdAt: createdAt,
    );
  }
}

abstract class CommunityService {
  Future<List<Post>> getPosts(String communityId, {String filter = 'Hot'});
  Future<List<Post>> getHomeFeed({String filter = 'Hot'});
  Stream<List<Post>> getPostsStream(String communityId);
  Future<void> createPost(String communityId, String title, {String? content, String? imageUrl});
  Future<void> votePost(String postId, int voteType);
  Future<String> uploadImage(String path, List<int> bytes);
  Future<List<Post>> searchPosts(String query);
  Future<List<Conversation>> searchCommunities(String query);
  Future<void> reportPost(String postId, String reason);
  
  static CommunityService _instance = LocalCommunityService();
  factory CommunityService() => _instance;
  static void setCurrentService(CommunityService service) => _instance = service;
}

class LocalCommunityService implements CommunityService {
  @override
  Future<List<Post>> getPosts(String communityId, {String filter = 'Hot'}) async => [];
  
  @override
  Future<List<Post>> getHomeFeed({String filter = 'Hot'}) async => [];

  @override
  Stream<List<Post>> getPostsStream(String communityId) async* {
    yield [];
  }
  
  @override
  Future<void> createPost(String communityId, String title, {String? content, String? imageUrl}) async {}
  
  @override
  Future<void> votePost(String postId, int voteType) async {}

  @override
  Future<String> uploadImage(String path, List<int> bytes) async => '';

  @override
  Future<List<Post>> searchPosts(String query) async => [];

  @override
  Future<List<Conversation>> searchCommunities(String query) async => [];

  @override
  Future<void> reportPost(String postId, String reason) async {}
}
