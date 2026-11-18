import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/models/community_comment_model.dart';
import 'package:maaddaa_harashii_app/core/models/community_post_model.dart';
import 'package:maaddaa_harashii_app/core/models/community_report_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/community/services/community_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/moderation_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/offline_sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_bootstrap.dart';

void main() {
  enableDemoFixturesForTest();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Student Community Module Tests', () {
    test('Post model serialization and category extension', () {
      final post = CommunityPostModel(
        id: 'test_post_01',
        title: 'Qormaata Aqidah',
        description: 'Barattoonni qabxii olaanaa galmeessan',
        authorId: 'teacher_01',
        authorName: 'Ustaz Kemal',
        authorRole: UserRole.teacher,
        category: CommunityCategory.studentAchievements,
        createdAt: DateTime.now(),
        achievement: const CommunityAchievementDetails(
          studentName: 'Aliyyii Ahmad',
          ranking: '1ffaa',
          score: 95.0,
          badgeType: 'goldCup',
          displayOption: AchievementDisplayOption.all,
          consentObtained: true,
        ),
      );

      final json = post.toJson();
      expect(json['category'], 'student_achievements');
      expect(json['achievement']['student_name'], 'Aliyyii Ahmad');

      final reconstructed = CommunityPostModel.fromJson(json);
      expect(reconstructed.id, 'test_post_01');
      expect(reconstructed.category, CommunityCategory.studentAchievements);
      expect(reconstructed.achievement?.score, 95.0);
    });

    test(
      'Single active reaction rule (enforce exactly 1 reaction per user)',
      () async {
        final service = CommunityService();
        const postId = 'post_01';
        const userId = 'student_test_react';

        // 1. Give 'like' reaction
        final post1 = await service.toggleReaction(
          postId: postId,
          userId: userId,
          reactionType: CommunityReactionType.like,
        );
        expect(post1.userReaction, CommunityReactionType.like);

        // 2. Change reaction to 'love' -> replaces previous 'like'
        final post2 = await service.toggleReaction(
          postId: postId,
          userId: userId,
          reactionType: CommunityReactionType.love,
        );
        expect(post2.userReaction, CommunityReactionType.love);

        // 3. Tap same reaction ('love') again -> removes reaction
        final post3 = await service.toggleReaction(
          postId: postId,
          userId: userId,
          reactionType: CommunityReactionType.love,
        );
        expect(post3.userReaction, isNull);
      },
    );

    test('Comments CRUD with text-only and edited flag', () async {
      final service = CommunityService();
      const postId = 'post_02';

      // Add comment
      final comment = await service.addComment(
        postId: postId,
        userId: 'student_commenter',
        userName: 'Zeyneba',
        userRole: UserRole.student,
        content: 'Barumsa gaarii dha, galatoomaa.',
      );
      expect(comment.isEdited, false);
      expect(comment.content, 'Barumsa gaarii dha, galatoomaa.');

      // Edit comment -> marks isEdited true
      final editRes = await service.editComment(
        postId: postId,
        commentId: comment.id,
        userId: 'student_commenter',
        newContent: 'Barumsa baay\'ee gaarii dha, galatoomaa.',
      );
      expect(editRes, true);

      final updatedComments = service.getComments(postId);
      final edited = updatedComments.firstWhere((c) => c.id == comment.id);
      expect(edited.isEdited, true);
      expect(edited.content.contains('baay\'ee'), true);

      // Delete comment
      final delRes = await service.deleteComment(
        postId: postId,
        commentId: comment.id,
        userId: 'student_commenter',
      );
      expect(delRes, true);
      expect(service.getComments(postId).any((c) => c.id == comment.id), false);
    });

    test('Bookmarking/Saving posts privately', () {
      final service = CommunityService();
      const postId = 'post_01';

      // Save
      final saved1 = service.toggleSavePost(postId);
      expect(saved1, true);
      expect(service.savedPostIds.contains(postId), true);
      expect(service.getSavedPosts().any((p) => p.id == postId), true);

      // Unsave
      final saved2 = service.toggleSavePost(postId);
      expect(saved2, false);
      expect(service.savedPostIds.contains(postId), false);
    });

    test('Moderation report protection & resolution', () async {
      final modService = ModerationService();

      // Submit report
      final reported = await modService.submitReport(
        contentId: 'post_01',
        contentType: ReportContentType.post,
        reporterId: 'student_reporter_01',
        reporterName: 'Private Student',
        reportedUserId: 'student_bad',
        reportedUserName: 'Offensive User',
        contentPreview: 'Inappropriate content',
        category: ReportCategory.inappropriate,
        reason: 'Violates educational conduct',
      );
      expect(reported, true);

      final pending = modService.pendingReports;
      expect(pending.isNotEmpty, true);
      final rep = pending.first;
      expect(
        rep.reporterName,
        'Private Student',
      ); // Retained in administrative record

      // Resolve report
      final resolved = await modService.resolveReport(
        reportId: rep.id,
        moderatorId: 'admin_001',
        moderatorName: 'Sheikh Dawid',
        moderatorRole: UserRole.admin,
        action: ModerationActionType.issueWarning,
        notes: 'First official warning issued.',
      );
      expect(resolved, true);
      expect(modService.getUserWarnings('student_bad').isNotEmpty, true);
    });

    test(
      'Offline sync service queues and synchronizes actions without duplicates',
      () async {
        final offlineService = OfflineSyncService();

        // Queue offline reaction
        await offlineService.queueReaction(
          postId: 'post_01',
          userId: 'student_offline',
          reactionType: CommunityReactionType.inspiring,
        );

        // Queue duplicate reaction for same user/post
        await offlineService.queueReaction(
          postId: 'post_01',
          userId: 'student_offline',
          reactionType: CommunityReactionType.support,
        );

        // Queue offline comment
        await offlineService.queueComment(
          postId: 'post_01',
          userId: 'student_offline',
          userName: 'Offline Student',
          userRole: UserRole.student,
          content: 'This was written offline.',
        );

        // Synchronize
        final syncedCount = await offlineService.synchronizeQueuedActions();
        expect(syncedCount, 2); // 1 deduplicated reaction + 1 comment
      },
    );
  });
}
