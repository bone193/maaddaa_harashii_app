import 'package:flutter/material.dart';

import '../../../core/models/community_comment_model.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/community_reaction_model.dart';
import '../../../core/models/community_report_model.dart';
import '../../../core/models/user_model.dart';
import '../services/community_service.dart';
import '../services/moderation_service.dart';
import '../services/offline_sync_service.dart';

class CommunityProvider with ChangeNotifier {
  final CommunityService _service = CommunityService();
  final ModerationService _moderationService = ModerationService();
  final OfflineSyncService _offlineSync = OfflineSyncService();

  List<CommunityPostModel> _posts = [];
  bool _isLoading = false;
  String _activeCategory = 'all';
  String _activeLanguage = 'all';
  String _searchQuery = '';
  String _sortBy = 'newest'; // 'newest' or 'popular'
  bool _videoAutoplayEnabled = false;

  List<CommunityPostModel> get posts => _posts;
  bool get isLoading => _isLoading;
  String get activeCategory => _activeCategory;
  String get activeLanguage => _activeLanguage;
  String get searchQuery => _searchQuery;
  String get sortBy => _sortBy;
  bool get videoAutoplayEnabled => _videoAutoplayEnabled;
  Set<String> get savedPostIds => _service.savedPostIds;

  CommunityProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    _videoAutoplayEnabled = await _offlineSync.isVideoAutoplayEnabled();
    notifyListeners();
  }

  Future<void> toggleVideoAutoplay(bool enabled) async {
    _videoAutoplayEnabled = enabled;
    await _offlineSync.setVideoAutoplayEnabled(enabled);
    notifyListeners();
  }

  /// Initialize and load posts
  Future<void> loadPosts({String? studentAcademicLevelId}) async {
    _isLoading = true;
    notifyListeners();

    // Trigger offline queue synchronization if online
    await _offlineSync.synchronizeQueuedActions();

    _posts = _service.getFeedPosts(
      studentAcademicLevelId: studentAcademicLevelId,
      categoryFilter: _activeCategory,
      languageFilter: _activeLanguage,
      searchQuery: _searchQuery,
      sortBy: _sortBy,
    );

    _isLoading = false;
    notifyListeners();
  }

  void setCategoryFilter(String category, {String? studentAcademicLevelId}) {
    _activeCategory = category;
    loadPosts(studentAcademicLevelId: studentAcademicLevelId);
  }

  void setLanguageFilter(String lang, {String? studentAcademicLevelId}) {
    _activeLanguage = lang;
    loadPosts(studentAcademicLevelId: studentAcademicLevelId);
  }

  void setSearchQuery(String query, {String? studentAcademicLevelId}) {
    _searchQuery = query;
    loadPosts(studentAcademicLevelId: studentAcademicLevelId);
  }

  void setSortBy(String sort, {String? studentAcademicLevelId}) {
    _sortBy = sort;
    loadPosts(studentAcademicLevelId: studentAcademicLevelId);
  }

  /// Toggle Reaction on a Post (Exactly 1 active reaction per user per post)
  Future<void> toggleReaction({
    required String postId,
    required String userId,
    required CommunityReactionType reactionType,
    bool isOnline = true,
  }) async {
    if (!isOnline) {
      await _offlineSync.queueReaction(
        postId: postId,
        userId: userId,
        reactionType: reactionType,
      );
    }

    final updated = await _service.toggleReaction(
      postId: postId,
      userId: userId,
      reactionType: reactionType,
    );

    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = updated;
      notifyListeners();
    }
  }

  /// Toggle Bookmark/Save Post
  bool toggleSavePost(String postId) {
    final isSaved = _service.toggleSavePost(postId);
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      _posts[index] = _posts[index].copyWith(isSaved: isSaved);
      notifyListeners();
    }
    return isSaved;
  }

  List<CommunityPostModel> getSavedPosts() {
    return _service.getSavedPosts();
  }

  /// Get Comments
  List<CommunityCommentModel> getComments(String postId) {
    return _service.getComments(postId);
  }

  /// Add Comment
  Future<CommunityCommentModel> addComment({
    required String postId,
    required String userId,
    required String userName,
    required UserRole userRole,
    required String content,
    String? userAvatarUrl,
    bool isOnline = true,
  }) async {
    if (!isOnline) {
      await _offlineSync.queueComment(
        postId: postId,
        userId: userId,
        userName: userName,
        userRole: userRole,
        content: content,
      );
    }

    final comment = await _service.addComment(
      postId: postId,
      userId: userId,
      userName: userName,
      userRole: userRole,
      content: content,
      userAvatarUrl: userAvatarUrl,
    );

    // Refresh post comment count in feed
    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      _posts[postIndex] = _posts[postIndex].copyWith(
        commentsCount: _posts[postIndex].commentsCount + 1,
      );
    }

    notifyListeners();
    return comment;
  }

  /// Edit Comment
  Future<bool> editComment({
    required String postId,
    required String commentId,
    required String userId,
    required String newContent,
  }) async {
    final success = await _service.editComment(
      postId: postId,
      commentId: commentId,
      userId: userId,
      newContent: newContent,
    );
    if (success) notifyListeners();
    return success;
  }

  /// Delete Comment
  Future<bool> deleteComment({
    required String postId,
    required String commentId,
    required String userId,
    bool isAdminAction = false,
  }) async {
    final success = await _service.deleteComment(
      postId: postId,
      commentId: commentId,
      userId: userId,
      isAdminAction: isAdminAction,
    );
    if (success) {
      final postIndex = _posts.indexWhere((p) => p.id == postId);
      if (postIndex != -1 && _posts[postIndex].commentsCount > 0) {
        _posts[postIndex] = _posts[postIndex].copyWith(
          commentsCount: _posts[postIndex].commentsCount - 1,
        );
      }
      notifyListeners();
    }
    return success;
  }

  /// Report Post or Comment
  Future<bool> reportContent({
    required String contentId,
    required ReportContentType contentType,
    required String reporterId,
    required String reporterName,
    required String reportedUserId,
    required String reportedUserName,
    required String contentPreview,
    required ReportCategory category,
    required String reason,
  }) async {
    return _moderationService.submitReport(
      contentId: contentId,
      contentType: contentType,
      reporterId: reporterId,
      reporterName: reporterName,
      reportedUserId: reportedUserId,
      reportedUserName: reportedUserName,
      contentPreview: contentPreview,
      category: category,
      reason: reason,
    );
  }

  /// Record View
  void recordView(String postId) {
    _service.incrementViewCount(postId);
  }
}
