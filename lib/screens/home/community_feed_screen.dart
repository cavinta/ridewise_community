import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../widgets/home/post_card.dart';
import '../../services/chat_service.dart';
import '../../models/chat_models.dart';
import '../../services/community_service.dart';
import 'community_detail_screen.dart';
import 'search_screen.dart';

class CommunityFeedScreen extends StatefulWidget {
  final VoidCallback? onNewPost;
  final VoidCallback? onStartCommunity;
  final VoidCallback? onDiscoverCommunities;
  final VoidCallback? onMenuPressed;

  const CommunityFeedScreen({
    super.key,
    this.onNewPost,
    this.onStartCommunity,
    this.onDiscoverCommunities,
    this.onMenuPressed,
  });

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  List<Post> _feedPosts = [];
  bool _isLoading = true;
  StreamSubscription? _feedSubscription;

  @override
  void initState() {
    super.initState();
    _setupFeedSubscription();
  }

  @override
  void dispose() {
    _feedSubscription?.cancel();
    super.dispose();
  }

  void _setupFeedSubscription() {
    setState(() => _isLoading = true);
    
    // Hardcoded initial posts
    final hardcodedPost = Post(
      id: 'welcome-post',
      communityId: 'c/ridewise',
      communityName: 'ridewise',
      communitySlug: 'ridewise',
      authorId: 'admin',
      authorName: 'RideWise Team',
      title: 'Welcome to RideWise! 🚲',
      content: 'We\'re thrilled to have you in our cycling community. Start by exploring local groups, sharing your favorite routes, or asking for gear advice. Happy riding!',
      imageUrl: 'https://images.unsplash.com/photo-1517649763962-0c623066013b?q=80&w=2070&auto=format&fit=crop',
      upvotes: 128,
      comments: 24,
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    );

    final dummyPost2 = Post(
      id: 'dummy-2',
      communityId: 'c/cycling',
      communityName: 'cycling',
      communitySlug: 'cycling',
      authorId: 'user2',
      authorName: 'RoadWarrior',
      title: 'Morning ride through the valley 🏔️',
      content: 'The air was crisp and the roads were empty. Best way to start the day. Who else is hitting the trails this weekend?',
      imageUrl: 'https://images.unsplash.com/photo-1474552226712-ac0f0961a954?q=80&w=2071&auto=format&fit=crop',
      upvotes: 85,
      comments: 12,
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    );

    final dummyPost3 = Post(
      id: 'dummy-3',
      communityId: 'c/fixie-culture',
      communityName: 'fixie-culture',
      communitySlug: 'fixie-culture',
      authorId: 'user3',
      authorName: 'FixedGearFan',
      title: 'New build day! ⛓️',
      content: 'Just finished putting together this track-inspired build for my daily commute. No brakes, no problems (mostly). What do you think of the color scheme?',
      imageUrl: 'https://images.unsplash.com/photo-1507035895480-2b3156c31fc8?q=80&w=2070&auto=format&fit=crop',
      upvotes: 210,
      comments: 45,
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
    );

    _feedSubscription = CommunityService().getHomeFeedStream().listen(
      (posts) {
        if (mounted) {
          setState(() {
            _feedPosts = [dummyPost3, hardcodedPost, dummyPost2, ...posts];
            _isLoading = false;
          });
        }
      },
      onError: (e) {
        if (mounted) {
          setState(() {
            _feedPosts = [dummyPost3, hardcodedPost, dummyPost2];
            _isLoading = false;
          });
        }
      },
    );
  }

  Future<void> _loadFeed() async {
    // Explicit refresh
    _feedSubscription?.cancel();
    _setupFeedSubscription();
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF184938);
    const screenBg = Color(0xFFF7F9F6);

    return Scaffold(
      backgroundColor: screenBg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Minimal Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Row(
                    children: [
                      if (widget.onMenuPressed != null)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: GestureDetector(
                            onTap: widget.onMenuPressed,
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFE4ECE5)),
                              ),
                              child: const Icon(
                                Icons.menu_rounded,
                                color: Color(0xFF173629),
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        'Home',
                        style: GoogleFonts.manrope(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF152C22),
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SearchScreen()),
                          );
                        },
                        icon: const Icon(Icons.search, size: 28),
                        color: const Color(0xFF152C22),
                      ),
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: Color(0xFFD2E3D6),
                        child: Icon(Icons.person, color: primaryGreen, size: 20),
                      ),
                    ],
                  ),
                ),

                // Feed & Discovery Content
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadFeed,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16),
                          // Community Discover Header Image (Card Style)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: GestureDetector(
                              onTap: widget.onDiscoverCommunities,
                              child: Container(
                                height: 160,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  image: const DecorationImage(
                                    image: NetworkImage(
                                        'https://images.unsplash.com/photo-1541625602330-2277a4c4bb99?q=80&w=2070&auto=format&fit=crop'),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        Colors.transparent,
                                        Colors.black.withOpacity(0.7),
                                      ],
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(24),
                                  alignment: Alignment.bottomLeft,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Discover Communities',
                                        style: GoogleFonts.manrope(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Connect with riders around the world',
                                        style: GoogleFonts.inter(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          if (_isLoading)
                            const Center(child: CircularProgressIndicator())
                          else if (_feedPosts.isEmpty)
                            Column(
                              children: [
                                _buildEmptyFeed(),
                                const SizedBox(height: 32),
                                _buildSuggestedSection(),
                              ],
                            )
                          else
                            Column(
                              children: [
                                ..._feedPosts.map((post) => Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                                      child: PostCard(
                                        post: post,
                                        onTap: () {
                                          // Handle post tap
                                        },
                                      ),
                                    )),
                                const SizedBox(height: 32),
                                _buildSuggestedSection(),
                              ],
                            ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Floating New Post Button
            Positioned(
              right: 16,
              bottom: 16,
              child: GestureDetector(
                onTap: widget.onNewPost,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: primaryGreen,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: primaryGreen.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'New post',
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildEmptyFeed() {
    return Padding(
      padding: const EdgeInsets.all(40.0),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.feed_outlined, size: 64, color: const Color(0xFF8A998E).withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              'Your feed is quiet.\nJoin some communities to see posts!',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(color: const Color(0xFF8A998E)),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: widget.onNewPost,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF184938),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text('Create your first post'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(Post post) {
    const primaryGreen = Color(0xFF184938);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE4ECE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xFFEEF5EF),
                child: Icon(Icons.directions_bike_rounded, color: primaryGreen, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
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
                    },
                    child: Text(
                      post.communityName != null ? 'c/${post.communityName}' : 'c/ridewise',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: const Color(0xFF152C22),
                      ),
                    ),
                  ),
                  Text(
                    'Posted by u/${post.authorName.replaceAll(' ', '_').toLowerCase()} • ${_formatDateTime(post.createdAt)} ago',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF75877C),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            post.title,
            style: GoogleFonts.manrope(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.4,
              color: const Color(0xFF152C22),
            ),
          ),
          if (post.content != null && post.content!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              post.content!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.5,
                color: const Color(0xFF152C22),
              ),
            ),
          ],
          if (post.imageUrl != null) ...[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                post.imageUrl!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              _buildPostStat(Icons.arrow_upward_rounded, post.upvotes.toString()),
              const SizedBox(width: 16),
              _buildPostStat(Icons.chat_bubble_outline_rounded, post.comments.toString()),
              const Spacer(),
              const Icon(Icons.share_outlined, color: Color(0xFF5E7065), size: 20),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inDays > 0) return '${difference.inDays}d';
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m';
    return 'now';
  }

  Widget _buildSuggestedSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suggested communities',
            style: GoogleFonts.manrope(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF152C22),
            ),
          ),
          const SizedBox(height: 16),
          StreamBuilder<List<Conversation>>(
            stream: ChatService().conversationsStream,
            initialData: ChatService().conversations,
            builder: (context, snapshot) {
              final communities = (snapshot.data ?? [])
                  .where((c) => c.userRole == 'Community')
                  .toList();

              if (communities.isEmpty) {
                return _buildEmptySuggested();
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                child: Row(
                  children: communities.map((community) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 16.0),
                      child: GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CommunityDetailScreen(community: community),
                            ),
                          );
                        },
                        child: _buildSuggestedCommunityCard(
                          name: 'c/${community.userName}',
                          riders: '1 rider', 
                          icon: _getIconForTopic(community.topics),
                          onJoin: () {
                            ChatService().joinCommunity(community.userId);
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySuggested() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFCFA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4ECE5)),
      ),
      child: Column(
        children: [
          Icon(Icons.groups_outlined, 
            size: 40, color: const Color(0xFF8A998E).withOpacity(0.5)),
          const SizedBox(height: 12),
          Text(
            'No communities yet',
            style: GoogleFonts.inter(
              color: const Color(0xFF8A998E),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForTopic(List<String> topics) {
    if (topics.isEmpty) return Icons.groups_rounded;
    final first = topics.first.toLowerCase();
    if (first.contains('fixie')) return Icons.directions_bike_rounded;
    if (first.contains('fit')) return Icons.pedal_bike_rounded;
    if (first.contains('mountain') || first.contains('mtb')) return Icons.terrain_rounded;
    if (first.contains('road')) return Icons.add_road_rounded;
    return Icons.groups_rounded;
  }

  Widget _buildPostStat(IconData icon, String label) {
    return Row(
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
    );
  }

  Widget _buildSuggestedCommunityCard({
    required String name,
    required String riders,
    required IconData icon,
    VoidCallback? onJoin,
  }) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFCFA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE4ECE5)),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: name.toLowerCase().contains('fixie') ? const Color(0xFF184938) : const Color(0xFFEEF5EF),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 32,
              color: name.toLowerCase().contains('fixie') ? Colors.white : const Color(0xFF184938),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF152C22),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            riders,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF75877C),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onJoin,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF184938),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
              child: const Text('Join'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 72,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE4ECE5))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(Icons.home_outlined, 'Home', isSelected: true),
          _buildNavItem(Icons.explore_outlined, 'Discover', onTap: widget.onDiscoverCommunities),
          _buildNavItem(Icons.add_box_outlined, 'Create', onTap: widget.onNewPost),
          _buildNavItem(Icons.notifications_none_rounded, 'Inbox', badgeCount: 3),
          _buildNavItem(Icons.person_outline_rounded, 'You'),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, {bool isSelected = false, int badgeCount = 0, VoidCallback? onTap}) {
    final color = isSelected ? const Color(0xFF184938) : const Color(0xFF5E7065);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(icon, color: color, size: 26),
              if (badgeCount > 0)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFC24136),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      badgeCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
