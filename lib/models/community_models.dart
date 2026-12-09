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

class CommunityComment {
  final String id;
  final String postId;
  final String authorId;
  final String authorName;
  final String? authorAvatarUrl;
  final String content;
  final DateTime createdAt;
  final int upvotes;
  final List<CommunityComment> replies;

  CommunityComment({
    required this.id,
    required this.postId,
    required this.authorId,
    required this.authorName,
    this.authorAvatarUrl,
    required this.content,
    required this.createdAt,
    this.upvotes = 0,
    this.replies = const [],
  });

  factory CommunityComment.fromSupabase(Map<String, dynamic> data) {
    final author = data['profiles'] as Map<String, dynamic>?;
    return CommunityComment(
      id: data['id'].toString(),
      postId: data['post_id'].toString(),
      authorId: data['user_id'],
      authorName: author != null 
          ? '${author['first_name']} ${author['last_name']}' 
          : 'Unknown',
      authorAvatarUrl: author?['avatar_url'],
      content: data['content'],
      createdAt: DateTime.parse(data['created_at']),
      upvotes: data['upvotes_count'] ?? 0,
      replies: [], // Handle replies if nested in query
    );
  }
}
