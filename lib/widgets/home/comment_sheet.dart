import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/community_models.dart';
import '../../services/community_service.dart';
import '../../theme/app_colors.dart';

class CommentSheet extends StatefulWidget {
  final Post post;
  final ScrollController? scrollController;

  const CommentSheet({super.key, required this.post, this.scrollController});

  @override
  State<CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<CommentSheet> {
  final TextEditingController _commentController = TextEditingController();
  List<CommunityComment> _comments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  Future<void> _loadComments() async {
    setState(() => _isLoading = true);
    try {
      final comments = await CommunityService().getComments(widget.post.id);
      setState(() {
        _comments = comments;
        
        // Add dummy comments if list is empty to satisfy the user request
        if (_comments.isEmpty) {
          _comments = [
            CommunityComment(
              id: 'd1',
              postId: widget.post.id,
              authorId: 'a1',
              authorName: 'Garga D mel',
              content: 'This post is exactly what we needed! RideWise is becoming amazing. 🚲',
              createdAt: DateTime.now().subtract(const Duration(hours: 3)),
              upvotes: 12,
              replies: [
                CommunityComment(
                  id: 'd2',
                  postId: widget.post.id,
                  authorId: 'a2',
                  authorName: 'Bulba Saur',
                  content: 'Agreed! Can\'t wait to see more updates.',
                  createdAt: DateTime.now().subtract(const Duration(hours: 2)),
                ),
              ],
            ),
            CommunityComment(
              id: 'd3',
              postId: widget.post.id,
              authorId: 'a3',
              authorName: 'Misty Blue',
              content: 'How do I join the weekend group rides?',
              createdAt: DateTime.now().subtract(const Duration(hours: 5)),
              upvotes: 4,
            ),
            CommunityComment(
              id: 'd4',
              postId: widget.post.id,
              authorId: 'a4',
              authorName: 'Brock Solid',
              content: 'Just sent you a DM with the details! Check your inbox.',
              createdAt: DateTime.now().subtract(const Duration(minutes: 45)),
            ),
          ];
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _submitComment({String? parentId}) async {
    if (_commentController.text.trim().isEmpty) return;

    final content = _commentController.text.trim();
    _commentController.clear();

    try {
      await CommunityService().addComment(
        widget.post.id,
        content,
        parentId: parentId,
      );
      _loadComments(); // Refresh comments
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to post comment: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFE8F0E9), // Light greenish background from image
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Comments',
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF5E7065),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(color: Color(0xFFD1DCD3), height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: widget.scrollController,
                    padding: const EdgeInsets.all(24),
                    itemCount: _comments.length,
                    itemBuilder: (context, index) {
                      return _CommentItem(
                        comment: _comments[index],
                        onReply: (parentId) {
                          // Handle reply - for now just focus input
                        },
                      );
                    },
                  ),
          ),
          _buildCommentInput(),
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFE8F0E9),
        border: Border(top: BorderSide(color: Color(0xFFD1DCD3))),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF7A1B1B), // Dark red from image
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: InputDecoration(
                        hintText: 'What do you think of this post',
                        hintStyle: GoogleFonts.inter(
                          color: const Color(0xFFA5B4AA),
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _submitComment(),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F1F1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFB4A0FF)),
                      ),
                      child: const Icon(
                        Icons.send_rounded,
                        size: 20,
                        color: Color(0xFF5E5E5E),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommentItem extends StatefulWidget {
  final CommunityComment comment;
  final Function(String) onReply;
  final bool isReply;

  const _CommentItem({
    required this.comment,
    required this.onReply,
    this.isReply = false,
  });

  @override
  State<_CommentItem> createState() => _CommentItemState();
}

class _CommentItemState extends State<_CommentItem> {
  bool _showReplies = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: widget.isReply ? 14 : 20,
              backgroundColor: widget.isReply ? const Color(0xFF142467) : const Color(0xFF7A1B1B),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        widget.comment.authorName,
                        style: GoogleFonts.manrope(
                          fontWeight: FontWeight.w700,
                          fontSize: widget.isReply ? 13 : 15,
                          color: const Color(0xFF184938),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${DateTime.now().difference(widget.comment.createdAt).inDays}d',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          color: const Color(0xFFA5B4AA),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.comment.content,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF152C22),
                    ),
                  ),
                  const SizedBox(height: 4),
                  GestureDetector(
                    onTap: () => widget.onReply(widget.comment.id),
                    child: Text(
                      'Reply',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF184938),
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                widget.comment.upvotes > 0 ? Icons.favorite : Icons.favorite_border,
                color: widget.comment.upvotes > 0 ? Colors.red : const Color(0xFFA5B4AA),
                size: 20,
              ),
              onPressed: () {},
            ),
          ],
        ),
        if (widget.comment.replies.isNotEmpty && !widget.isReply) ...[
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_showReplies)
                  GestureDetector(
                    onTap: () => setState(() => _showReplies = true),
                    child: Row(
                      children: [
                        Container(width: 20, height: 1, color: const Color(0xFF5E7065)),
                        const SizedBox(width: 8),
                        Text(
                          'View ${widget.comment.replies.length} more reply',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF5E7065),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(width: 20, height: 1, color: const Color(0xFF5E7065)),
                      ],
                    ),
                  )
                else ...[
                  ...widget.comment.replies.map((reply) => Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: _CommentItem(
                          comment: reply,
                          onReply: widget.onReply,
                          isReply: true,
                        ),
                      )),
                  GestureDetector(
                    onTap: () => setState(() => _showReplies = false),
                    child: Row(
                      children: [
                        Container(width: 20, height: 1, color: const Color(0xFF5E7065)),
                        const SizedBox(width: 8),
                        Text(
                          'Unview reply',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF5E7065),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(width: 20, height: 1, color: const Color(0xFF5E7065)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}
