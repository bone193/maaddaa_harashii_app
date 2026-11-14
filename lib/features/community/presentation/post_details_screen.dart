import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/community_comment_model.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/community_provider.dart';

class PostDetailsScreen extends StatefulWidget {
  final CommunityPostModel post;

  const PostDetailsScreen({super.key, required this.post});

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  final TextEditingController _commentCtrl = TextEditingController();
  final FocusNode _commentFocus = FocusNode();
  late CommunityPostModel _currentPost;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _currentPost = widget.post;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommunityProvider>().recordView(_currentPost.id);
    });
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    _commentFocus.dispose();
    super.dispose();
  }

  void _submitComment() async {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;

    final authProv = context.read<AuthProvider>();
    final user = authProv.currentUser;
    final liveProfile = authProv.currentProfile;

    final userId = user?.id ?? 'student_001';
    final userName = liveProfile?.fullName ?? user?.fullName ?? 'Barataa';
    final userRole = user?.role ?? UserRole.student;

    setState(() => _isSubmitting = true);
    _commentCtrl.clear();
    _commentFocus.unfocus();

    await context.read<CommunityProvider>().addComment(
      postId: _currentPost.id,
      userId: userId,
      userName: userName,
      userRole: userRole,
      content: text,
      userAvatarUrl: liveProfile?.profilePhotoUrl,
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
        _currentPost = _currentPost.copyWith(
          commentsCount: _currentPost.commentsCount + 1,
        );
      });
    }
  }

  void _showEditCommentDialog(CommunityCommentModel comment, AppLocalizations loc) {
    final editCtrl = TextEditingController(text: comment.content);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          loc.translate('editCommentTitle'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: editCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            hintText: loc.translate('writeCommentHint'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('cancel')),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              final newText = editCtrl.text.trim();
              if (newText.isNotEmpty) {
                await context.read<CommunityProvider>().editComment(
                  postId: _currentPost.id,
                  commentId: comment.id,
                  userId: comment.userId,
                  newContent: newText,
                );
                if (mounted) Navigator.of(ctx).pop();
              }
            },
            child: Text(loc.translate('save')),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteComment(CommunityCommentModel comment, AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          loc.translate('deleteCommentTitle'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: Text(loc.translate('deleteCommentConfirmMsg')),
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
              await context.read<CommunityProvider>().deleteComment(
                postId: _currentPost.id,
                commentId: comment.id,
                userId: comment.userId,
              );
              if (mounted) {
                Navigator.of(ctx).pop();
                setState(() {
                  if (_currentPost.commentsCount > 0) {
                    _currentPost = _currentPost.copyWith(
                      commentsCount: _currentPost.commentsCount - 1,
                    );
                  }
                });
              }
            },
            child: Text(loc.translate('delete')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final commProv = context.watch<CommunityProvider>();
    final authProv = context.watch<AuthProvider>();
    final currentUserId = authProv.currentUser?.id ?? 'student_001';
    final isAdmin = authProv.currentUser?.role == UserRole.admin;

    final comments = commProv.getComments(_currentPost.id);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          loc.translate('postDetailsTitle'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _currentPost.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: AppColors.goldAccent,
            ),
            tooltip: loc.translate('savePost'),
            onPressed: () {
              final saved = commProv.toggleSavePost(_currentPost.id);
              setState(() => _currentPost = _currentPost.copyWith(isSaved: saved));
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Author Header
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primaryContainer,
                        child: const Icon(Icons.person_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentPost.authorName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                            Text(
                              _currentPost.authorRole == UserRole.admin
                                  ? 'Bulchaa (Admin)'
                                  : 'Barsiisaa (Teacher)',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                        ),
                        child: Text(
                          _currentPost.category.value.replaceAll('_', ' ').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Title
                  Text(
                    _currentPost.title,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimaryLight,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Achievement Card (if present)
                  if (_currentPost.achievement != null) ...[
                    _buildAchievementCard(_currentPost.achievement!, loc),
                    const SizedBox(height: 12),
                  ],

                  // Description
                  Text(
                    _currentPost.description,
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondaryLight,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Media (Image / Video preview)
                  if (_currentPost.mediaUrls.isNotEmpty) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(
                        _currentPost.mediaUrls.first,
                        fit: BoxFit.cover,
                        height: 220,
                        width: double.infinity,
                        errorBuilder: (_, __, ___) => Container(
                          height: 160,
                          color: AppColors.primaryContainer,
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_outlined,
                            size: 40,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Reactions Bar
                  _buildReactionsBar(currentUserId),
                  const Divider(height: 28),

                  // Comments Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${loc.translate('commentsTitle')} (${comments.length})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        loc.translate('textOnlyCommentsNote'),
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF64748B),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Comments List
                  if (comments.isEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        loc.translate('noCommentsYet'),
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                      ),
                    ),
                  ] else ...[
                    ...comments.map((c) => _buildCommentTile(c, currentUserId, isAdmin, loc)),
                  ],
                ],
              ),
            ),
          ),

          // Comment Composer Input Box at Bottom
          Container(
            padding: EdgeInsets.only(
              left: 14,
              right: 14,
              top: 10,
              bottom: MediaQuery.of(context).padding.bottom + 10,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentCtrl,
                    focusNode: _commentFocus,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _submitComment(),
                    decoration: InputDecoration(
                      hintText: loc.translate('writeCommentHint'),
                      hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: _isSubmitting ? null : _submitComment,
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 19),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementCard(CommunityAchievementDetails ach, AppLocalizations loc) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFFBEB), Color(0xFFFEF3C7)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.goldAccent, width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.goldAccent.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Color(0xFFB45309),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ach.studentName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF78350F),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${ach.ranking ?? ""} ${ach.score != null ? "• Qabxii: ${ach.score}%" : ""}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF92400E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReactionsBar(String currentUserId) {
    final commProv = context.read<CommunityProvider>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: CommunityReactionType.values.map((react) {
          final isSelected = _currentPost.userReaction == react;
          final count = _currentPost.reactionsCount[react] ?? 0;

          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () async {
              await commProv.toggleReaction(
                postId: _currentPost.id,
                userId: currentUserId,
                reactionType: react,
              );
              final updated = commProv.posts.firstWhere(
                (p) => p.id == _currentPost.id,
                orElse: () => _currentPost,
              );
              setState(() => _currentPost = updated);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryContainer : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                border: isSelected
                    ? Border.all(color: AppColors.primary.withOpacity(0.5))
                    : null,
              ),
              child: Row(
                children: [
                  Text(react.emoji, style: const TextStyle(fontSize: 16)),
                  if (count > 0) ...[
                    const SizedBox(width: 4),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? AppColors.primary : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCommentTile(
    CommunityCommentModel comment,
    String currentUserId,
    bool isAdmin,
    AppLocalizations loc,
  ) {
    final isOwnComment = comment.userId == currentUserId;
    final canDelete = isOwnComment || isAdmin;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                comment.userName,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              Row(
                children: [
                  if (comment.isEdited)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Text(
                        '(${loc.translate('editedIndicator')})',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  if (isOwnComment)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 15, color: Color(0xFF64748B)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: loc.translate('edit'),
                      onPressed: () => _showEditCommentDialog(comment, loc),
                    ),
                  if (canDelete) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, size: 15, color: AppColors.rubyRed),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      tooltip: loc.translate('delete'),
                      onPressed: () => _confirmDeleteComment(comment, loc),
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            comment.content,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondaryLight,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
