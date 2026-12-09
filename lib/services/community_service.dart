import 'dart:async';
import '../models/chat_models.dart';
import '../models/community_models.dart';

export '../models/community_models.dart';

abstract class CommunityService {
  Future<List<Post>> getPosts(String communityId, {String filter = 'Hot'});
  Future<List<Post>> getHomeFeed({String filter = 'Hot'});
  Stream<List<Post>> getHomeFeedStream({String filter = 'Hot'});
  Stream<List<Post>> getPostsStream(String communityId);
  Future<void> createPost(String communityId, String title, {String? content, String? imageUrl});
  Future<void> votePost(String postId, int voteType);
  Future<void> addComment(String postId, String content, {String? parentId});
  Future<List<CommunityComment>> getComments(String postId);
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
  Stream<List<Post>> getHomeFeedStream({String filter = 'Hot'}) async* {
    yield [];
  }

  @override
  Stream<List<Post>> getPostsStream(String communityId) async* {
    yield [];
  }
  
  @override
  Future<void> createPost(String communityId, String title, {String? content, String? imageUrl}) async {}
  
  @override
  Future<void> votePost(String postId, int voteType) async {}

  @override
  Future<void> addComment(String postId, String content, {String? parentId}) async {}

  @override
  Future<List<CommunityComment>> getComments(String postId) async {
    return [
      CommunityComment(
        id: '1',
        postId: postId,
        authorId: 'user1',
        authorName: 'Garga D mel',
        content: 'Ohh Sheesh',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
        upvotes: 12,
        replies: [
          CommunityComment(
            id: '2',
            postId: postId,
            authorId: 'user2',
            authorName: 'Bulba Saur',
            content: 'Sheeshable',
            createdAt: DateTime.now().subtract(const Duration(days: 4)),
          ),
        ],
      ),
      CommunityComment(
        id: '3',
        postId: postId,
        authorId: 'user3',
        authorName: 'Garga D mel',
        content: 'Ohh Sheesh',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }

  @override
  Future<String> uploadImage(String path, List<int> bytes) async => '';

  @override
  Future<List<Post>> searchPosts(String query) async => [];

  @override
  Future<List<Conversation>> searchCommunities(String query) async => [];

  @override
  Future<void> reportPost(String postId, String reason) async {}
}
