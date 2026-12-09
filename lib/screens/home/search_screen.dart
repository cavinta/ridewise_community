import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_colors.dart';
import '../../services/community_service.dart';
import '../../models/chat_models.dart';
import 'community_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<Post> _postResults = [];
  List<Conversation> _communityResults = [];
  bool _isLoading = false;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    try {
      final posts = await CommunityService().searchPosts(query);
      final communities = await CommunityService().searchCommunities(query);

      setState(() {
        _postResults = posts;
        _communityResults = communities;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Search failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.brandDarkGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Search RideWise',
            hintStyle: GoogleFonts.inter(color: AppColors.textMuted),
            border: InputBorder.none,
          ),
          style: GoogleFonts.inter(color: AppColors.brandDarkGreen),
          onSubmitted: _performSearch,
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.brandDarkGreen,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.brandDarkGreen,
          tabs: const [
            Tab(text: 'Posts'),
            Tab(text: 'Communities'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : !_hasSearched
              ? _buildInitialState()
              : TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPostsList(),
                    _buildCommunitiesList(),
                  ],
                ),
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search, size: 64, color: AppColors.textMuted.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Search for posts or communities',
            style: GoogleFonts.inter(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsList() {
    if (_postResults.isEmpty) {
      return _buildNoResults('No posts found');
    }

    return ListView.builder(
      itemCount: _postResults.length,
      itemBuilder: (context, index) {
        final post = _postResults[index];
        return _buildPostItem(post);
      },
    );
  }

  Widget _buildPostItem(Post post) {
    return InkWell(
      onTap: () {
        // Navigate to post detail or community detail for now
        if (post.communitySlug != null) {
          _navigateToCommunity(post.communitySlug!, post.communityName ?? 'Community');
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: Color(0xFFE4ECE5))),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'c/${post.communityName ?? 'unknown'}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.brandDarkGreen,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '• u/${post.authorName}',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              post.title,
              style: GoogleFonts.manrope(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.brandDarkGreen,
              ),
            ),
            if (post.content != null && post.content!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                post.content!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCommunitiesList() {
    if (_communityResults.isEmpty) {
      return _buildNoResults('No communities found');
    }

    return ListView.builder(
      itemCount: _communityResults.length,
      itemBuilder: (context, index) {
        final community = _communityResults[index];
        return ListTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFEEF5EF),
            child: Icon(Icons.directions_bike, color: AppColors.brandDarkGreen),
          ),
          title: Text(
            'c/${community.userName}',
            style: GoogleFonts.manrope(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            community.description ?? 'No description',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CommunityDetailScreen(community: community)),
          ),
        );
      },
    );
  }

  Widget _buildNoResults(String message) {
    return Center(
      child: Text(message, style: GoogleFonts.inter(color: AppColors.textMuted)),
    );
  }

  void _navigateToCommunity(String slug, String name) {
     Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CommunityDetailScreen(
          community: Conversation(
            userId: 'c/$slug',
            userName: name,
            userRole: 'Community',
            messages: [],
          ),
        ),
      ),
    );
  }
}
