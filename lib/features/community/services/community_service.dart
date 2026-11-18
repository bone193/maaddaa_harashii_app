import 'package:flutter/foundation.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/models/community_comment_model.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/community_reaction_model.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';
import 'audit_log_service.dart';
import 'staff_permission_service.dart';

class CommunityService {
  static final CommunityService _instance = CommunityService._internal();
  factory CommunityService() => _instance;
  CommunityService._internal() {
    if (SupabaseConfig.demoDataEnabled) _initializeDemoPosts();
  }

  final AuditLogService _auditLogService = AuditLogService();
  final StaffPermissionService _staffService = StaffPermissionService();

  final List<CommunityPostModel> _posts = [];
  final Map<String, List<CommunityCommentModel>> _commentsByPostId = {};
  final Map<String, CommunityReactionModel> _userReactions =
      {}; // '${postId}_${userId}' -> reaction
  final Set<String> _savedPostIds = {}; // current student's saved post IDs

  List<CommunityPostModel> get allPosts =>
      SupabaseConfig.demoDataEnabled ? List.unmodifiable(_posts) : const [];
  Set<String> get savedPostIds => SupabaseConfig.demoDataEnabled
      ? Set.unmodifiable(_savedPostIds)
      : const {};

  void _initializeDemoPosts() {
    if (_posts.isNotEmpty) return;
    final now = DateTime.now();

    // 1. Pinned Achievement Post (DEMO)
    final post1 = CommunityPostModel(
      id: 'post_01',
      title:
          'Milkaa\'ina Qormaata Ji\'aa: Barattoota Qabxii Ol\'aanaa Galmeessan',
      description: 'Barattoonni keenya qormaata barnoota Aqidah fi Fiqh ji\'a darbe keessatti qabxii fakkeenya gaarii ta\'e fidan galatoomaa. Rabbiin beekumsa qabatamaa fi barakaa isiniif haa dabalu.',
      mediaUrls: [
        'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?w=800&auto=format&fit=crop&q=80',
      ],
      mediaType: CommunityMediaType.image,
      authorId: 'admin_001',
      authorName: 'Sheikh Dawid Mohammed Shune',
      authorRole: UserRole.admin,
      category: CommunityCategory.studentAchievements,
      audienceType: CommunityAudienceType.all,
      language: 'om',
      createdAt: now.subtract(const Duration(hours: 5)),
      publishedAt: now.subtract(const Duration(hours: 5)),
      isPinned: true,
      viewCount: 142,
      reactionsCount: {
        CommunityReactionType.like: 28,
        CommunityReactionType.love: 15,
        CommunityReactionType.support: 9,
        CommunityReactionType.celebrate: 34,
        CommunityReactionType.inspiring: 18,
      },
      commentsCount: 3,
      achievement: const CommunityAchievementDetails(
        studentName: 'Aliyyii Ahmad',
        ranking: 'Sadarkaa 1ffaa',
        score: 98.5,
        badgeType: 'goldCup',
        displayOption: AchievementDisplayOption.all,
        consentObtained: true,
      ),
      isDemo: true,
    );

    // 2. Motivational Message (DEMO)
    final post2 = CommunityPostModel(
      id: 'post_02',
      title: 'Ergaa Guyyaa: Barbaacha Beekumsaa fi Obsa',
      description: 'Imalli barumsaa obsa guddaa barbaada. Guyyaa guyyaan darsii tokko qalbiin dhaggeeffachuun jireenya keessan qajeelcha. "Nama karaa beekumsa ittiin barbaadu deeme Rabbiin karaa jannataa isaaf laaffisa." — Hadiisa',
      mediaType: CommunityMediaType.textOnly,
      authorId: 'teacher_01',
      authorName: 'Ustaz Kemal Ahmed',
      authorRole: UserRole.teacher,
      category: CommunityCategory.motivationalMessages,
      audienceType: CommunityAudienceType.all,
      language: 'om',
      createdAt: now.subtract(const Duration(days: 1)),
      publishedAt: now.subtract(const Duration(days: 1)),
      isPinned: false,
      viewCount: 210,
      reactionsCount: {
        CommunityReactionType.like: 42,
        CommunityReactionType.love: 31,
        CommunityReactionType.support: 14,
        CommunityReactionType.celebrate: 8,
        CommunityReactionType.inspiring: 55,
      },
      commentsCount: 2,
      isDemo: true,
    );

    // 3. Educational Photos (DEMO)
    final post3 = CommunityPostModel(
      id: 'post_03',
      title: 'Fakkiiwwan Darsii Tajweed fi Seerota Qiraatii',
      description: 'Makhraja fi Sifaata qubeewwanii haala salphaan qophaa\'an fakkii kanaan ilaalaa qoradhaa. Kitaaba Tajweed keessatti fuula 14 irratti argama.',
      mediaUrls: [
        'https://images.unsplash.com/photo-1542816417-0983c9c9ad53?w=800&auto=format&fit=crop&q=80',
      ],
      mediaType: CommunityMediaType.image,
      authorId: 'teacher_02',
      authorName: 'Ustaz Fuad Ibrahim',
      authorRole: UserRole.teacher,
      category: CommunityCategory.educationalPhotos,
      audienceType: CommunityAudienceType.academicLevel,
      audienceReferenceName: 'Sadarkaa 1ffaa',
      language: 'om',
      createdAt: now.subtract(const Duration(days: 2)),
      publishedAt: now.subtract(const Duration(days: 2)),
      isPinned: false,
      viewCount: 88,
      reactionsCount: {
        CommunityReactionType.like: 19,
        CommunityReactionType.love: 12,
        CommunityReactionType.support: 5,
        CommunityReactionType.celebrate: 2,
        CommunityReactionType.inspiring: 24,
      },
      commentsCount: 1,
      isDemo: true,
    );

    // 4. Educational Video (DEMO)
    final post4 = CommunityPostModel(
      id: 'post_04',
      title: 'Viidiyoo Gabaabaa: Haala Salaataa Sirrii Akka Sunnaatti',
      description: 'Rukuu\'a fi Sujuuda keessatti dogoggoroota yeroo baay\'ee mul\'atan fi sirreeffama isaanii viidiyoo kana keessatti ilaalaa.',
      mediaUrls: [
        'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4',
      ],
      mediaType: CommunityMediaType.video,
      authorId: 'admin_001',
      authorName: 'Sheikh Dawid Mohammed Shune',
      authorRole: UserRole.admin,
      category: CommunityCategory.educationalVideos,
      audienceType: CommunityAudienceType.all,
      language: 'om',
      createdAt: now.subtract(const Duration(days: 3)),
      publishedAt: now.subtract(const Duration(days: 3)),
      isPinned: false,
      viewCount: 340,
      reactionsCount: {
        CommunityReactionType.like: 65,
        CommunityReactionType.love: 44,
        CommunityReactionType.support: 20,
        CommunityReactionType.celebrate: 11,
        CommunityReactionType.inspiring: 78,
      },
      commentsCount: 4,
      isDemo: true,
    );

    // 5. Draft awaiting Admin Approval (DEMO for Admin management testing)
    final post5 = CommunityPostModel(
      id: 'post_draft_01',
      title: 'Gabaasa Sagantaa Qajeelfama Ramadaanaa',
      description: 'Barsiisotaan kan qophaa\'e qajeelfama soomaa fi sagantaa darsii dabalataa Ramadaanaaf ta\'u.',
      mediaType: CommunityMediaType.textOnly,
      authorId: 'teacher_02',
      authorName: 'Ustaz Fuad Ibrahim',
      authorRole: UserRole.teacher,
      category: CommunityCategory.generalEducational,
      audienceType: CommunityAudienceType.all,
      language: 'om',
      createdAt: now.subtract(const Duration(hours: 2)),
      status: CommunityPostStatus.pendingApproval,
      isPinned: false,
      isDemo: true,
    );

    _posts.addAll([post1, post2, post3, post4, post5]);

    // Demo comments
    _commentsByPostId['post_01'] = [
      CommunityCommentModel(
        id: 'comm_01',
        postId: 'post_01',
        userId: 'student_002',
        userName: 'Faaximaa Hasan',
        content: 'MashaAllah! Baguma gammaddan obboleessa keenya Aliyyii.',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      CommunityCommentModel(
        id: 'comm_02',
        postId: 'post_01',
        userId: 'student_003',
        userName: 'Zeyneba Mohammed',
        content: 'Ustaz keenya galatoomaa, carraaqqiin kun nuufis kakka\'umsa guddaadha.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      CommunityCommentModel(
        id: 'comm_03',
        postId: 'post_01',
        userId: 'admin_001',
        userName: 'Sheikh Dawid Mohammed Shune',
        userRole: UserRole.admin,
        content: 'Barattoonni hunduu fakkeenya kana hordofuudhaan darsiilee irratti akka ciman dhaamsa kooti.',
        createdAt: now.subtract(const Duration(hours: 1)),
      ),
    ];

    _commentsByPostId['post_02'] = [
      CommunityCommentModel(
        id: 'comm_04',
        postId: 'post_02',
        userId: 'student_001',
        userName: 'Aliyyii Ahmad',
        content: 'Jazaakumullaahu Kheeyran Ustaz, ergaa baay\'ee nama onnachiisu dha.',
        createdAt: now.subtract(const Duration(hours: 18)),
      ),
    ];
  }

  /// Get feed posts respecting Audience Restrictions & Status
  List<CommunityPostModel> getFeedPosts({
    required String? studentAcademicLevelId,
    String? categoryFilter,
    String? languageFilter,
    String? searchQuery,
    String sortBy = 'newest', // 'newest' or 'popular'
  }) {
    if (!SupabaseConfig.demoDataEnabled) return const [];
    final publishedPosts = _posts.where((p) {
      if (p.status != CommunityPostStatus.published) return false;

      // Audience Authorization Enforcement
      if (p.audienceType == CommunityAudienceType.academicLevel &&
          p.audienceReferenceId != null &&
          studentAcademicLevelId != null &&
          p.audienceReferenceId != studentAcademicLevelId) {
        return false;
      }

      // Category filter
      if (categoryFilter != null &&
          categoryFilter.isNotEmpty &&
          categoryFilter != 'all' &&
          p.category.value != categoryFilter) {
        return false;
      }

      // Language filter
      if (languageFilter != null &&
          languageFilter.isNotEmpty &&
          languageFilter != 'all' &&
          p.language != languageFilter) {
        return false;
      }

      // Search Query
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.toLowerCase().trim();
        final inTitle = p.title.toLowerCase().contains(q);
        final inDesc = p.description.toLowerCase().contains(q);
        final inAuthor = p.authorName.toLowerCase().contains(q);
        if (!inTitle && !inDesc && !inAuthor) return false;
      }

      return true;
    }).toList();

    // Sort
    if (sortBy == 'popular') {
      publishedPosts.sort((a, b) {
        final aScore = a.totalReactions * 2 + a.viewCount + a.commentsCount * 3;
        final bScore = b.totalReactions * 2 + b.viewCount + b.commentsCount * 3;
        return bScore.compareTo(aScore);
      });
    } else {
      // Newest first, with pinned posts always pinned at the top
      publishedPosts.sort((a, b) {
        if (a.isPinned && !b.isPinned) return -1;
        if (!a.isPinned && b.isPinned) return 1;
        final aDate = a.publishedAt ?? a.createdAt;
        final bDate = b.publishedAt ?? b.createdAt;
        return bDate.compareTo(aDate);
      });
    }

    return publishedPosts;
  }

  /// Get pending approvals for Admin / Senior Teacher
  List<CommunityPostModel> getPendingApprovals() {
    if (!SupabaseConfig.demoDataEnabled) return const [];
    return _posts
        .where((p) => p.status == CommunityPostStatus.pendingApproval)
        .toList();
  }

  /// Get drafts and scheduled posts
  List<CommunityPostModel> getDraftsAndScheduled({String? authorId}) {
    if (!SupabaseConfig.demoDataEnabled) return const [];
    return _posts.where((p) {
      final isDraftOrSched =
          p.status == CommunityPostStatus.draft ||
          p.status == CommunityPostStatus.scheduled;
      if (!isDraftOrSched) return false;
      if (authorId != null && p.authorId != authorId) return false;
      return true;
    }).toList();
  }

  /// Toggle Reaction (Exactly ONE active reaction per user per post)
  Future<CommunityPostModel> toggleReaction({
    required String postId,
    required String userId,
    required CommunityReactionType reactionType,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) {
      throw StateError('Community reactions require an available backend.');
    }
    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex == -1) throw Exception('Post not found');

    final post = _posts[postIndex];
    final key = '${postId}_${userId}';
    final existingReaction = _userReactions[key];

    final newCounts = Map<CommunityReactionType, int>.from(post.reactionsCount);
    CommunityReactionType? updatedUserReaction;

    if (existingReaction != null &&
        existingReaction.reactionType == reactionType) {
      // Tap again on the same reaction -> REMOVE IT
      _userReactions.remove(key);
      newCounts[reactionType] = (newCounts[reactionType] ?? 1) - 1;
      if (newCounts[reactionType]! < 0) newCounts[reactionType] = 0;
      updatedUserReaction = null;
    } else {
      if (existingReaction != null) {
        // Switching reaction: decrement previous
        final prev = existingReaction.reactionType;
        newCounts[prev] = (newCounts[prev] ?? 1) - 1;
        if (newCounts[prev]! < 0) newCounts[prev] = 0;
      }
      // Add new
      _userReactions[key] = CommunityReactionModel(
        id: 'react_${DateTime.now().millisecondsSinceEpoch}',
        postId: postId,
        userId: userId,
        reactionType: reactionType,
        createdAt: DateTime.now(),
      );
      newCounts[reactionType] = (newCounts[reactionType] ?? 0) + 1;
      updatedUserReaction = reactionType;
    }

    final updatedPost = post.copyWith(
      reactionsCount: newCounts,
      userReaction: updatedUserReaction,
      clearUserReaction: updatedUserReaction == null,
    );

    _posts[postIndex] = updatedPost;
    return updatedPost;
  }

  /// Increment View Count
  void incrementViewCount(String postId) {
    if (!SupabaseConfig.demoDataEnabled) return;
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(
        viewCount: _posts[index].viewCount + 1,
      );
    }
  }

  /// Toggle Save/Bookmark Post
  bool toggleSavePost(String postId) {
    if (!SupabaseConfig.demoDataEnabled) return false;
    if (_savedPostIds.contains(postId)) {
      _savedPostIds.remove(postId);
      _updatePostSavedState(postId, false);
      return false;
    } else {
      _savedPostIds.add(postId);
      _updatePostSavedState(postId, true);
      return true;
    }
  }

  void _updatePostSavedState(String postId, bool isSaved) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(isSaved: isSaved);
    }
  }

  List<CommunityPostModel> getSavedPosts() {
    if (!SupabaseConfig.demoDataEnabled) return const [];
    return _posts.where((p) => _savedPostIds.contains(p.id)).toList();
  }

  /// Get Comments for a Post
  List<CommunityCommentModel> getComments(String postId) {
    if (!SupabaseConfig.demoDataEnabled) return const [];
    final list = _commentsByPostId[postId] ?? [];
    return list.where((c) => !c.isDeleted && !c.isModerated).toList();
  }

  /// Add Comment (Students, Admins, Teachers)
  Future<CommunityCommentModel> addComment({
    required String postId,
    required String userId,
    required String userName,
    required UserRole userRole,
    required String content,
    String? userAvatarUrl,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) {
      throw StateError('Community comments require an available backend.');
    }
    final comment = CommunityCommentModel(
      id: 'comm_${DateTime.now().millisecondsSinceEpoch}',
      postId: postId,
      userId: userId,
      userName: userName,
      userRole: userRole,
      userAvatarUrl: userAvatarUrl,
      content: content.trim(),
      createdAt: DateTime.now(),
    );

    _commentsByPostId.putIfAbsent(postId, () => []).add(comment);

    // Update commentsCount on post
    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      _posts[postIndex] = _posts[postIndex].copyWith(
        commentsCount: _posts[postIndex].commentsCount + 1,
      );
    }

    return comment;
  }

  /// Edit Comment
  Future<bool> editComment({
    required String postId,
    required String commentId,
    required String userId,
    required String newContent,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final list = _commentsByPostId[postId];
    if (list == null) return false;
    final index = list.indexWhere(
      (c) => c.id == commentId && c.userId == userId,
    );
    if (index == -1) return false;

    list[index] = list[index].copyWith(
      content: newContent.trim(),
      isEdited: true,
      editedAt: DateTime.now(),
    );
    return true;
  }

  /// Delete Comment
  Future<bool> deleteComment({
    required String postId,
    required String commentId,
    required String userId,
    bool isAdminAction = false,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final list = _commentsByPostId[postId];
    if (list == null) return false;
    final index = list.indexWhere(
      (c) => c.id == commentId && (isAdminAction || c.userId == userId),
    );
    if (index == -1) return false;

    list[index] = list[index].copyWith(
      isDeleted: true,
      isModerated: isAdminAction,
    );

    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1 && _posts[postIndex].commentsCount > 0) {
      _posts[postIndex] = _posts[postIndex].copyWith(
        commentsCount: _posts[postIndex].commentsCount - 1,
      );
    }

    return true;
  }

  /// Create Post (Authorized Admins & Teachers only)
  Future<CommunityPostModel> createPost({
    required String authorId,
    required String authorName,
    required UserRole authorRole,
    required String title,
    required String description,
    required CommunityCategory category,
    CommunityMediaType mediaType = CommunityMediaType.textOnly,
    List<String> mediaUrls = const [],
    CommunityAudienceType audienceType = CommunityAudienceType.all,
    String? audienceReferenceId,
    String? audienceReferenceName,
    String language = 'om',
    bool submitForApproval = false,
    DateTime? scheduledAt,
    CommunityAchievementDetails? achievement,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) {
      throw StateError('Community posting requires an available backend.');
    }
    final canPublishDirectly =
        authorRole == UserRole.admin ||
        _staffService.hasPermission(
          authorId,
          StaffPermission.publishCommunityPostsDirectly,
        );

    final status = (!canPublishDirectly || submitForApproval)
        ? CommunityPostStatus.pendingApproval
        : (scheduledAt != null && scheduledAt.isAfter(DateTime.now()))
        ? CommunityPostStatus.scheduled
        : CommunityPostStatus.published;

    final newPost = CommunityPostModel(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      mediaUrls: mediaUrls,
      mediaType: mediaType,
      authorId: authorId,
      authorName: authorName,
      authorRole: authorRole,
      category: category,
      audienceType: audienceType,
      audienceReferenceId: audienceReferenceId,
      audienceReferenceName: audienceReferenceName,
      language: language,
      createdAt: DateTime.now(),
      publishedAt: status == CommunityPostStatus.published
          ? DateTime.now()
          : null,
      scheduledAt: scheduledAt,
      status: status,
      achievement: achievement,
      isDemo: false,
    );

    _posts.insert(0, newPost);

    await _auditLogService.logEvent(
      userId: authorId,
      userName: authorName,
      userRole: authorRole,
      action: status == CommunityPostStatus.published
          ? 'POST_PUBLISHED'
          : 'POST_SUBMITTED_FOR_APPROVAL',
      entityType: 'CommunityPost',
      entityId: newPost.id,
      newValue: status.name,
      reason: 'Post created with category: ${category.name}',
    );

    return newPost;
  }

  /// Approve Post (Admin / Senior Staff)
  Future<bool> approvePost({
    required String postId,
    required String approverId,
    required String approverName,
    required UserRole approverRole,
    String? notes,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return false;

    final post = _posts[index];
    _posts[index] = post.copyWith(
      status: CommunityPostStatus.published,
      publishedAt: DateTime.now(),
      rejectionReason: null,
    );

    await _auditLogService.logEvent(
      userId: approverId,
      userName: approverName,
      userRole: approverRole,
      action: 'POST_APPROVED',
      entityType: 'CommunityPost',
      entityId: postId,
      previousValue: post.status.name,
      newValue: CommunityPostStatus.published.name,
      reason: notes ?? 'Qabiyyee darsiilee mirkaneesseera.',
    );

    return true;
  }

  /// Reject Post with reason
  Future<bool> rejectPost({
    required String postId,
    required String reviewerId,
    required String reviewerName,
    required UserRole reviewerRole,
    required String rejectionReason,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return false;

    final post = _posts[index];
    _posts[index] = post.copyWith(
      status: CommunityPostStatus.rejected,
      rejectionReason: rejectionReason,
    );

    await _auditLogService.logEvent(
      userId: reviewerId,
      userName: reviewerName,
      userRole: reviewerRole,
      action: 'POST_REJECTED',
      entityType: 'CommunityPost',
      entityId: postId,
      previousValue: post.status.name,
      newValue: CommunityPostStatus.rejected.name,
      reason: rejectionReason,
    );

    return true;
  }

  /// Toggle Pin/Unpin Post
  Future<bool> togglePinPost({
    required String postId,
    required String adminId,
    required String adminName,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return false;

    final newPinned = !_posts[index].isPinned;
    _posts[index] = _posts[index].copyWith(isPinned: newPinned);

    await _auditLogService.logEvent(
      userId: adminId,
      userName: adminName,
      userRole: UserRole.admin,
      action: newPinned ? 'POST_PINNED' : 'POST_UNPINNED',
      entityType: 'CommunityPost',
      entityId: postId,
      reason: newPinned ? 'Post pinned to top of feed' : 'Post unpinned',
    );

    return newPinned;
  }

  /// Archive / Delete Post
  Future<bool> removePost({
    required String postId,
    required String adminId,
    required String adminName,
    required String reason,
  }) async {
    if (!SupabaseConfig.demoDataEnabled) return false;
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return false;

    final post = _posts[index];
    _posts[index] = post.copyWith(status: CommunityPostStatus.archived);

    await _auditLogService.logEvent(
      userId: adminId,
      userName: adminName,
      userRole: UserRole.admin,
      action: 'POST_ARCHIVED_OR_REMOVED',
      entityType: 'CommunityPost',
      entityId: postId,
      previousValue: post.status.name,
      newValue: CommunityPostStatus.archived.name,
      reason: reason,
    );

    return true;
  }
}
