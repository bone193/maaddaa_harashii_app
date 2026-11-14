import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/community_report_model.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../services/staff_permission_service.dart';
import 'create_post_screen.dart';
import 'post_details_screen.dart';
import 'saved_posts_screen.dart';
import 'student_activity_report_screen.dart';

class CommunityFeedScreen extends StatefulWidget {
  const CommunityFeedScreen({super.key});

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProv = context.read<AuthProvider>();
      final levelId = authProv.currentProfile?.academicLevelId;
      context.read<CommunityProvider>().loadPosts(studentAcademicLevelId: levelId);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showReportDialog(CommunityPostModel post, AppLocalizations loc) {
    ReportCategory selectedCategory = ReportCategory.inappropriate;
    final reasonCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Row(
              children: [
                const Icon(Icons.flag_rounded, color: AppColors.rubyRed, size: 22),
                const SizedBox(width: 8),
                Text(
                  loc.translate('reportPostTitle'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    loc.translate('reportReasonInstruction'),
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReportCategory>(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: loc.translate('categoryLabel'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    items: ReportCategory.values.map((cat) {
                      return DropdownMenuItem(
                        value: cat,
                        child: Text(cat.value.replaceAll('_', ' ').toUpperCase()),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setModalState(() => selectedCategory = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: loc.translate('reportReasonHint'),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(loc.translate('cancel')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.rubyRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () async {
                  final reason = reasonCtrl.text.trim();
                  if (reason.isEmpty) return;

                  final authProv = context.read<AuthProvider>();
                  final currentUserId = authProv.currentUser?.id ?? 'student_001';
                  final currentUserName =
                      authProv.currentProfile?.fullName ?? authProv.currentUser?.fullName ?? 'Barataa';

                  await context.read<CommunityProvider>().reportContent(
                    contentId: post.id,
                    contentType: ReportContentType.post,
                    reporterId: currentUserId,
                    reporterName: currentUserName,
                    reportedUserId: post.authorId,
                    reportedUserName: post.authorName,
                    contentPreview: post.title,
                    category: selectedCategory,
                    reason: reason,
                  );

                  if (mounted) {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(loc.translate('reportSubmittedMsg')),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  }
                },
                child: Text(loc.translate('submitReportBtn')),
              ),
            ],
          );
        },
      ),
    );
  }

  void _sharePost(CommunityPostModel post, AppLocalizations loc) {
    Clipboard.setData(
      ClipboardData(
        text: 'Maaddaa Haraashii — ${post.title}\nhttps://maaddaaharashii.edu/community/${post.id}',
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.translate('linkCopiedSuccess')),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final commProv = context.watch<CommunityProvider>();
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final staffService = StaffPermissionService();

    final canCreatePosts = user?.role == UserRole.admin ||
        staffService.hasPermission(user?.id ?? '', StaffPermission.createCommunityPosts);

    final posts = commProv.posts;

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          title: Text(
            loc.translate('communityFeedTitle'),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          actions: [
            // Video Autoplay toggle
            IconButton(
              icon: Icon(
                commProv.videoAutoplayEnabled
                    ? Icons.play_circle_fill_rounded
                    : Icons.play_disabled_rounded,
                color: Colors.white70,
                size: 22,
              ),
              tooltip: loc.translate('videoAutoplaySetting'),
              onPressed: () {
                final next = !commProv.videoAutoplayEnabled;
                commProv.toggleVideoAutoplay(next);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      next
                          ? loc.translate('videoAutoplayOn')
                          : loc.translate('videoAutoplayOff'),
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
            // Saved posts button
            IconButton(
              icon: const Icon(Icons.bookmark_outline_rounded, color: Colors.white, size: 22),
              tooltip: loc.translate('savedPostsTitle'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SavedPostsScreen()),
                );
              },
            ),
            // Student personal activity button
            IconButton(
              icon: const Icon(Icons.insights_rounded, color: AppColors.goldAccent, size: 22),
              tooltip: loc.translate('myActivityTitle'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const StudentActivityReportScreen(),
                  ),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Search Bar & Filter Controls
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: Colors.white,
              child: Column(
                children: [
                  // Search Field
                  TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: loc.translate('searchCommunityHint'),
                      hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                commProv.setSearchQuery('');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                    ),
                    onChanged: (val) => commProv.setSearchQuery(val),
                  ),
                  const SizedBox(height: 8),

                  // Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('all', loc.translate('allCategories'), commProv),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'student_achievements',
                          loc.translate('catAchievements'),
                          commProv,
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'motivational_messages',
                          loc.translate('catMotivational'),
                          commProv,
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'educational_photos',
                          loc.translate('catPhotos'),
                          commProv,
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'educational_videos',
                          loc.translate('catVideos'),
                          commProv,
                        ),
                        const SizedBox(width: 6),
                        _buildFilterChip(
                          'general_educational',
                          loc.translate('catGeneral'),
                          commProv,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),

                  // Language & Sorting Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Language filter
                      Row(
                        children: [
                          const Icon(Icons.translate_rounded, size: 14, color: Color(0xFF64748B)),
                          const SizedBox(width: 4),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: commProv.activeLanguage,
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                              items: const [
                                DropdownMenuItem(value: 'all', child: Text('Afaan Hunda (All)')),
                                DropdownMenuItem(value: 'om', child: Text('Afaan Oromoo')),
                                DropdownMenuItem(value: 'am', child: Text('አማርኛ')),
                                DropdownMenuItem(value: 'ar', child: Text('العربية')),
                                DropdownMenuItem(value: 'en', child: Text('English')),
                              ],
                              onChanged: (val) {
                                if (val != null) commProv.setLanguageFilter(val);
                              },
                            ),
                          ),
                        ],
                      ),
                      // Sort by (Newest or Popular)
                      Row(
                        children: [
                          const Icon(Icons.sort_rounded, size: 14, color: Color(0xFF64748B)),
                          const SizedBox(width: 4),
                          DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: commProv.sortBy,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'newest',
                                  child: Text(loc.translate('sortNewestFirst')),
                                ),
                                DropdownMenuItem(
                                  value: 'popular',
                                  child: Text(loc.translate('sortMostPopular')),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) commProv.setSortBy(val);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Posts List
            Expanded(
              child: commProv.isLoading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : posts.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.forum_outlined, size: 48, color: Color(0xFFCBD5E1)),
                                const SizedBox(height: 12),
                                Text(
                                  loc.translate('noPostsFound'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: () => commProv.loadPosts(),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(12),
                            itemCount: posts.length,
                            itemBuilder: (context, index) {
                              final post = posts[index];
                              return _buildPostCard(post, user?.id ?? 'student_001', loc);
                            },
                          ),
                        ),
            ),
          ],
        ),
        // Floating Action Button for Authorized Teachers & Admins
        floatingActionButton: canCreatePosts
            ? FloatingActionButton.extended(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_rounded),
                label: Text(
                  loc.translate('createPostBtn'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () async {
                  final created = await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const CreatePostScreen()),
                  );
                  if (created == true) {
                    commProv.loadPosts();
                  }
                },
              )
            : null,
      ),
    );
  }

  Widget _buildFilterChip(String key, String label, CommunityProvider prov) {
    final isSelected = prov.activeCategory == key;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      labelStyle: TextStyle(
        fontSize: 11.5,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        color: isSelected ? Colors.white : const Color(0xFF475569),
      ),
      selectedColor: AppColors.primary,
      backgroundColor: const Color(0xFFF1F5F9),
      side: BorderSide(
        color: isSelected ? AppColors.primary : const Color(0xFFCBD5E1),
      ),
      onSelected: (_) => prov.setCategoryFilter(key),
    );
  }

  Widget _buildPostCard(CommunityPostModel post, String currentUserId, AppLocalizations loc) {
    final commProv = context.read<CommunityProvider>();

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: post.isPinned ? AppColors.goldAccent : const Color(0xFFE2E8F0),
          width: post.isPinned ? 1.5 : 1.0,
        ),
      ),
      elevation: 0,
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Pinned Banner (if pinned)
          if (post.isPinned)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: const BoxDecoration(
                color: Color(0xFFFFFBEB),
                borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.push_pin_rounded, size: 14, color: Color(0xFFB45309)),
                  const SizedBox(width: 6),
                  Text(
                    loc.translate('pinnedPostBanner'),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF92400E),
                    ),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Author row
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primaryContainer,
                      child: const Icon(Icons.person_rounded, size: 20, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.authorName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                post.authorRole == UserRole.admin ? 'Admin' : 'Teacher',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text('•', style: TextStyle(color: Color(0xFF94A3B8))),
                              const SizedBox(width: 6),
                              Text(
                                '${post.createdAt.day}/${post.createdAt.month}/${post.createdAt.year}',
                                style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Three dots menu (Report, Copy Link)
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 18, color: Color(0xFF64748B)),
                      onSelected: (val) {
                        if (val == 'report') {
                          _showReportDialog(post, loc);
                        } else if (val == 'share') {
                          _sharePost(post, loc);
                        }
                      },
                      itemBuilder: (ctx) => [
                        PopupMenuItem(
                          value: 'share',
                          child: Row(
                            children: [
                              const Icon(Icons.share_rounded, size: 16),
                              const SizedBox(width: 8),
                              Text(loc.translate('shareLink')),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'report',
                          child: Row(
                            children: [
                              const Icon(Icons.flag_outlined, size: 16, color: AppColors.rubyRed),
                              const SizedBox(width: 8),
                              Text(loc.translate('reportPost'), style: const TextStyle(color: AppColors.rubyRed)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PostDetailsScreen(post: post),
                      ),
                    );
                  },
                  child: Text(
                    post.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimaryLight,
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Achievement Card (if achievement post)
                if (post.achievement != null) ...[
                  _buildAchievementPill(post.achievement!),
                  const SizedBox(height: 8),
                ],

                // Description
                Text(
                  post.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondaryLight,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),

                // Media Thumbnail (if present)
                if (post.mediaUrls.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      children: [
                        Image.network(
                          post.mediaUrls.first,
                          fit: BoxFit.cover,
                          height: 180,
                          width: double.infinity,
                          errorBuilder: (_, __, ___) => Container(
                            height: 140,
                            color: AppColors.primaryContainer,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.image_outlined,
                              size: 36,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        if (post.mediaType == CommunityMediaType.video)
                          Positioned.fill(
                            child: Container(
                              color: Colors.black.withOpacity(0.25),
                              alignment: Alignment.center,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.play_arrow_rounded,
                                  color: AppColors.primary,
                                  size: 28,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                const SizedBox(height: 12),

                // Reactions & Actions Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Reaction Bar with 5 reactions
                    Row(
                      children: CommunityReactionType.values.map((react) {
                        final isSelected = post.userReaction == react;
                        final count = post.reactionsCount[react] ?? 0;

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            commProv.toggleReaction(
                              postId: post.id,
                              userId: currentUserId,
                              reactionType: react,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
                            child: Row(
                              children: [
                                Text(react.emoji, style: const TextStyle(fontSize: 15)),
                                if (count > 0) ...[
                                  const SizedBox(width: 3),
                                  Text(
                                    '$count',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? AppColors.primary
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    // Comments button & Bookmark
                    Row(
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PostDetailsScreen(post: post),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 16,
                                  color: Color(0xFF64748B),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${post.commentsCount}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            post.isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 19,
                            color: post.isSaved
                                ? AppColors.goldAccent
                                : const Color(0xFF64748B),
                          ),
                          tooltip: loc.translate('savePost'),
                          onPressed: () => commProv.toggleSavePost(post.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementPill(CommunityAchievementDetails ach) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.goldAccent.withOpacity(0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.emoji_events_rounded, color: Color(0xFFB45309), size: 16),
          const SizedBox(width: 6),
          Text(
            '${ach.studentName} ${ach.ranking != null ? "• ${ach.ranking}" : ""} ${ach.score != null ? "(${ach.score}%)" : ""}',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF78350F),
            ),
          ),
        ],
      ),
    );
  }
}
