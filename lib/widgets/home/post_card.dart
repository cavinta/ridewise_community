import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:any_link_preview/any_link_preview.dart';
import '../../services/community_service.dart';
import '../../theme/app_colors.dart';
import '../../services/chat_service.dart';
import '../../models/chat_models.dart';
import '../../screens/home/community_detail_screen.dart';
import 'comment_sheet.dart';

class PostCard extends StatelessWidget {
  final Post post;
  final VoidCallback? onTap;

  const PostCard({
    super.key,
    required this.post,
    this.onTap,
  });

  String _formatDateTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 0) return '${difference.inDays}d';
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m';
    return 'now';
  }

  String? _extractUrl(String? text) {
    if (text == null) return null;
    final urlRegExp = RegExp(
        r'((https?|ftp|file):\/\/[-A-Z0-9+&@#\/%?=~_|!:,.;]*[-A-Z0-9+&@#\/%=~_|])',
        caseSensitive: false);
    final match = urlRegExp.firstMatch(text);
    return match?.group(0);
  }

  @override
  Widget build(BuildContext context) {
    final url = _extractUrl(post.content);
    final isUpvoted = post.myVote == 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE4ECE5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => _navigateToCommunity(context),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: Color(0xFFEEF5EF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.directions_bike_rounded,
                            color: AppColors.brandDarkGreen, size: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () => _navigateToCommunity(context),
                            child: Text(
                              post.communityName != null
                                  ? 'c/${post.communityName}'
                                  : 'c/ridewise',
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: const Color(0xFF152C22),
                              ),
                            ),
                          ),
                          Text(
                            'u/${post.authorName.replaceAll(' ', '_').toLowerCase()} • ${_formatDateTime(post.createdAt)} ago',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF75877C),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.more_horiz, color: Color(0xFF75877C)),
                      onPressed: () => _showModerationOptions(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  post.title,
                  style: GoogleFonts.manrope(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                    color: const Color(0xFF152C22),
                  ),
                ),
                if (post.content != null && post.content!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    post.content!,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.5,
                      color: const Color(0xFF334139),
                    ),
                  ),
                ],
                if (url != null) ...[
                  const SizedBox(height: 16),
                  AnyLinkPreview(
                    link: url,
                    displayDirection: UIDirection.uiDirectionHorizontal,
                    cache: const Duration(days: 7),
                    backgroundColor: const Color(0xFFF7F9F6),
                    borderRadius: 16,
                    removeElevation: true,
                    boxShadow: const [],
                    titleStyle: GoogleFonts.manrope(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF152C22),
                    ),
                    bodyStyle: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF75877C),
                    ),
                    errorWidget: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F9F6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.link, color: AppColors.brandDarkGreen),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              url,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                color: AppColors.brandDarkGreen,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                if (post.imageUrl != null) ...[
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      post.imageUrl!,
                      height: 240,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        height: 100,
                        color: const Color(0xFFF7F9F6),
                        child: const Icon(Icons.broken_image_outlined,
                            color: Color(0xFFB5C0B8)),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    _buildVoteButton(context, isUpvoted),
                    const SizedBox(width: 16),
                    _buildStatItem(
                      Icons.chat_bubble_outline_rounded,
                      post.comments.toString(),
                      onTap: () => _showCommentDialog(context),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.share_outlined,
                          color: Color(0xFF5E7065), size: 20),
                      onPressed: () {
                        // Handle share
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCommentDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, scrollController) => CommentSheet(
          post: post,
          scrollController: scrollController,
        ),
      ),
    );
  }

  void _navigateToCommunity(BuildContext context) {
    if (post.communitySlug != null) {
      final conv = ChatService().conversations.firstWhere(
            (c) => c.userId == 'c/${post.communitySlug}',
            orElse: () => Conversation(
              userId: 'c/${post.communitySlug}',
              userName: post.communityName ?? 'Community',
              userRole: 'Community',
              messages: [],
            ),
          );
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CommunityDetailScreen(community: conv),
        ),
      );
    }
  }

  void _showModerationOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: Colors.red),
              title: Text('Report Post',
                  style: GoogleFonts.inter(color: Colors.red)),
              onTap: () {
                Navigator.pop(context);
                _reportPost(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.block),
              title: const Text('Block User'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_off_outlined),
              title: const Text('Mute Community'),
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _reportPost(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Report Post', style: GoogleFonts.manrope(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildReportOption(context, 'Spam'),
            _buildReportOption(context, 'Inappropriate Content'),
            _buildReportOption(context, 'Harassment'),
            _buildReportOption(context, 'Other'),
          ],
        ),
      ),
    );
  }

  Widget _buildReportOption(BuildContext context, String reason) {
    return ListTile(
      title: Text(reason, style: GoogleFonts.inter()),
      onTap: () async {
        Navigator.pop(context);
        try {
          await CommunityService().reportPost(post.id, reason);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thank you. We will review this post.'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to report: $e')),
          );
        }
      },
    );
  }

  Widget _buildVoteButton(BuildContext context, bool isUpvoted) {
    return GestureDetector(
      onTap: () {
        CommunityService().votePost(post.id, isUpvoted ? 0 : 1);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isUpvoted
              ? const Color(0xFFFF4500).withOpacity(0.1)
              : const Color(0xFFF1F4F2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(
              Icons.arrow_upward_rounded,
              size: 18,
              color: isUpvoted ? const Color(0xFFFF4500) : const Color(0xFF5E7065),
            ),
            const SizedBox(width: 6),
            Text(
              post.upvotes.toString(),
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isUpvoted ? const Color(0xFFFF4500) : const Color(0xFF152C22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF5E7065)),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF5E7065),
            ),
          ),
        ],
      ),
    );
  }
}
