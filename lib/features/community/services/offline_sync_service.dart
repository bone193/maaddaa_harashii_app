import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/user_model.dart';
import 'community_service.dart';

class OfflineSyncService {
  static final OfflineSyncService _instance = OfflineSyncService._internal();
  factory OfflineSyncService() => _instance;
  OfflineSyncService._internal();

  static const String _queuedReactionsKey = 'community_queued_reactions';
  static const String _queuedCommentsKey = 'community_queued_comments';
  static const String _videoAutoplayKey = 'community_video_autoplay_enabled';

  final CommunityService _communityService = CommunityService();

  /// Check video autoplay preference (Default: false to save student data)
  Future<bool> isVideoAutoplayEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_videoAutoplayKey) ?? false;
  }

  /// Toggle video autoplay preference
  Future<void> setVideoAutoplayEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_videoAutoplayKey, enabled);
  }

  /// Queue an offline reaction
  Future<void> queueReaction({
    required String postId,
    required String userId,
    required CommunityReactionType reactionType,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final queued = prefs.getStringList(_queuedReactionsKey) ?? [];

    final item = {
      'id': '${postId}_${userId}',
      'post_id': postId,
      'user_id': userId,
      'reaction_type': reactionType.value,
      'timestamp': DateTime.now().toIso8601String(),
    };

    // Remove any existing queued reaction for this post/user to avoid duplicate submissions
    queued.removeWhere((raw) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return decoded['id'] == item['id'];
      } catch (_) {
        return false;
      }
    });

    queued.add(jsonEncode(item));
    await prefs.setStringList(_queuedReactionsKey, queued);
    debugPrint('💾 [OfflineSyncService] Queued offline reaction for post: $postId');
  }

  /// Queue an offline comment
  Future<void> queueComment({
    required String postId,
    required String userId,
    required String userName,
    required UserRole userRole,
    required String content,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final queued = prefs.getStringList(_queuedCommentsKey) ?? [];

    final item = {
      'id': 'off_comm_${DateTime.now().millisecondsSinceEpoch}',
      'post_id': postId,
      'user_id': userId,
      'user_name': userName,
      'user_role': userRole.name,
      'content': content,
      'timestamp': DateTime.now().toIso8601String(),
    };

    queued.add(jsonEncode(item));
    await prefs.setStringList(_queuedCommentsKey, queued);
    debugPrint('💾 [OfflineSyncService] Queued offline comment for post: $postId');
  }

  /// Synchronize queued reactions and comments with duplicate suppression
  Future<int> synchronizeQueuedActions() async {
    final prefs = await SharedPreferences.getInstance();
    int syncedCount = 0;

    // 1. Sync Reactions
    final queuedReactions = prefs.getStringList(_queuedReactionsKey) ?? [];
    if (queuedReactions.isNotEmpty) {
      for (final raw in queuedReactions) {
        try {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          final postId = decoded['post_id'] as String;
          final userId = decoded['user_id'] as String;
          final reaction = CommunityReactionTypeExtension.fromString(
            decoded['reaction_type'] as String?,
          );

          await _communityService.toggleReaction(
            postId: postId,
            userId: userId,
            reactionType: reaction,
          );
          syncedCount++;
        } catch (e) {
          debugPrint('⚠️ [OfflineSyncService] Error syncing reaction: $e');
        }
      }
      await prefs.remove(_queuedReactionsKey);
    }

    // 2. Sync Comments
    final queuedComments = prefs.getStringList(_queuedCommentsKey) ?? [];
    if (queuedComments.isNotEmpty) {
      for (final raw in queuedComments) {
        try {
          final decoded = jsonDecode(raw) as Map<String, dynamic>;
          final postId = decoded['post_id'] as String;
          final userId = decoded['user_id'] as String;
          final userName = decoded['user_name'] as String;
          final role = UserRole.values.firstWhere(
            (e) => e.name == decoded['user_role'],
            orElse: () => UserRole.student,
          );
          final content = decoded['content'] as String;

          await _communityService.addComment(
            postId: postId,
            userId: userId,
            userName: userName,
            userRole: role,
            content: content,
          );
          syncedCount++;
        } catch (e) {
          debugPrint('⚠️ [OfflineSyncService] Error syncing comment: $e');
        }
      }
      await prefs.remove(_queuedCommentsKey);
    }

    if (syncedCount > 0) {
      debugPrint('✅ [OfflineSyncService] Successfully synchronized $syncedCount offline items');
    }
    return syncedCount;
  }
}
