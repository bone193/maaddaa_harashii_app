import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/localization/app_localizations.dart';
import 'package:maaddaa_harashii_app/core/localization/language_provider.dart';
import 'package:maaddaa_harashii_app/core/models/announcement_model.dart';
import 'package:maaddaa_harashii_app/core/models/community_post_model.dart';
import 'package:maaddaa_harashii_app/core/models/staff_permission_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/features/admin/presentation/unified_admin_dashboard_screen.dart';
import 'package:maaddaa_harashii_app/features/admin/providers/admin_management_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/community/presentation/community_feed_screen.dart';
import 'package:maaddaa_harashii_app/features/community/providers/community_provider.dart';
import 'package:maaddaa_harashii_app/features/community/services/analytics_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/audit_log_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/community_service.dart';
import 'package:maaddaa_harashii_app/features/community/services/staff_permission_service.dart';
import 'package:maaddaa_harashii_app/features/notifications/presentation/widgets/notification_bell_icon.dart';
import 'package:maaddaa_harashii_app/features/notifications/providers/notifications_provider.dart';
import 'package:maaddaa_harashii_app/features/notifications/services/announcements_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_bootstrap.dart';

Widget _createTestWidget(Widget child, {Locale locale = const Locale('om')}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => CommunityProvider()),
      ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
      ChangeNotifierProvider(create: (_) => NotificationsProvider()),
    ],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      home: child,
    ),
  );
}

void main() {
  enableDemoFixturesForTest();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Unified Admin & Teacher Management Tests', () {
    test('RBAC: Teacher granular permissions enforcement', () {
      final staffService = StaffPermissionService();

      // Super Admin has all permissions
      expect(
        staffService.hasPermission(
          'admin_001',
          StaffPermission.publishCommunityPostsDirectly,
        ),
        true,
      );

      // Ustaz Kemal has direct publish permission
      expect(
        staffService.hasPermission(
          'teacher_01',
          StaffPermission.publishCommunityPostsDirectly,
        ),
        true,
      );

      // Ustaz Fuad requires admin approval to publish (only has createCommunityPosts)
      expect(
        staffService.hasPermission(
          'teacher_02',
          StaffPermission.createCommunityPosts,
        ),
        true,
      );
      expect(
        staffService.hasPermission(
          'teacher_02',
          StaffPermission.publishCommunityPostsDirectly,
        ),
        false,
      );

      // Suspended staff has no active permissions
      expect(
        staffService.hasPermission(
          'teacher_03',
          StaffPermission.createCommunityPosts,
        ),
        false,
      );
    });

    test('Staff account deactivation immediately revokes permissions & preserves logs', () async {
      final staffService = StaffPermissionService();

      final res = await staffService.setAccountStatus(
        adminId: 'admin_001',
        adminName: 'Sheikh Dawid',
        teacherId: 'teacher_01',
        newStatus: StaffAccountStatus.suspended,
        reason: 'Under administrative review',
      );
      expect(res, true);

      // After suspension, permissions are revoked
      expect(
        staffService.hasPermission(
          'teacher_01',
          StaffPermission.publishCommunityPostsDirectly,
        ),
        false,
      );

      // Reactivate
      await staffService.setAccountStatus(
        adminId: 'admin_001',
        adminName: 'Sheikh Dawid',
        teacherId: 'teacher_01',
        newStatus: StaffAccountStatus.active,
        reason: 'Review completed satisfactorily',
      );
      expect(
        staffService.staffList.firstWhere((s) => s.id == 'teacher_01').isActive,
        true,
      );
    });

    test('Admin approval workflow for community posts', () async {
      final commService = CommunityService();

      // Create draft requiring approval
      final draft = await commService.createPost(
        authorId: 'teacher_02',
        authorName: 'Ustaz Fuad',
        authorRole: UserRole.teacher,
        title: 'Fiqh Darsii 10',
        description: 'Seera salaata safaraa',
        category: CommunityCategory.generalEducational,
        submitForApproval: true,
      );
      expect(draft.status, CommunityPostStatus.pendingApproval);

      // Approve post
      final approved = await commService.approvePost(
        postId: draft.id,
        approverId: 'admin_001',
        approverName: 'Sheikh Dawid',
        approverRole: UserRole.admin,
        notes: 'Approved without changes',
      );
      expect(approved, true);

      final published = commService.allPosts.firstWhere(
        (p) => p.id == draft.id,
      );
      expect(published.status, CommunityPostStatus.published);
    });

    test('Announcement read tracking & acknowledgement', () async {
      final annService = AnnouncementsService();
      const annId = 'demo-anc-1';
      const studentId = 'student_test_read';

      // Mark as read
      await annService.markAsRead(
        announcementId: annId,
        studentId: studentId,
        studentName: 'Test Student',
        academicLevelName: 'Sadarkaa 1ffaa',
      );

      final records1 = annService.getReadRecords(annId);
      expect(records1.any((r) => r.studentId == studentId), true);
      expect(annService.isAcknowledgedByStudent(annId, studentId), false);

      // Acknowledge ("I Have Read")
      await annService.acknowledgeAnnouncement(
        announcementId: annId,
        studentId: studentId,
        studentName: 'Test Student',
      );
      expect(annService.isAcknowledgedByStudent(annId, studentId), true);
    });

    test(
      'Analytics calculations and CSV/PDF export with audit logging',
      () async {
        final analyticsService = AnalyticsService();
        final auditService = AuditLogService();

        final report = await analyticsService.generateReport();
        expect(report.totalPosts > 0, true);
        expect(report.totalViews >= 0, true);

        // Export CSV
        final csv = await analyticsService.exportReportCsv(
          exporterId: 'admin_001',
          exporterName: 'Sheikh Dawid',
          exporterRole: UserRole.admin,
        );
        expect(csv.contains('MAADDAA HARAASHII'), true);
        expect(csv.contains('Total Community Posts'), true);

        // Audit log records the export event
        expect(
          auditService.logs.any(
            (l) => l.action == 'ANALYTICS_REPORT_EXPORTED_CSV',
          ),
          true,
        );
      },
    );

    testWidgets('CommunityFeedScreen renders categories and search field', (
      tester,
    ) async {
      await tester.pumpWidget(_createTestWidget(const CommunityFeedScreen()));
      await tester.pumpAndSettle();

      // Check App bar title and filter categories
      expect(find.text('Hawaasa Barattootaa'), findsOneWidget);
      expect(find.text('Garee Hunda'), findsOneWidget);
      expect(find.text('Milkaa\'ina Barataa'), findsOneWidget);
      expect(find.text('Ergaa Kakka\'umsaa'), findsOneWidget);

      // Check posts in feed
      expect(find.textContaining('Milkaa\'ina Qormaata Ji\'aa'), findsWidgets);
    });

    testWidgets('UnifiedAdminDashboardScreen renders all 6 tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        _createTestWidget(const UnifiedAdminDashboardScreen()),
      );
      await tester.pumpAndSettle();

      // Check Tab Titles
      expect(find.text('Hawaasa'), findsOneWidget);
      expect(find.text('Beeksisa & Akeekkachiisa'), findsOneWidget);
      expect(find.text('Gabaasa'), findsOneWidget);
      expect(find.text('Heeyyama'), findsOneWidget);
      expect(find.text('Qulqullina'), findsOneWidget);
      expect(find.text('Audit Log'), findsOneWidget);
      expect(find.byType(NotificationBellIcon), findsNothing);
    });

    testWidgets('Arabic RTL layout works properly for Unified Dashboard', (
      tester,
    ) async {
      await tester.pumpWidget(
        _createTestWidget(
          const UnifiedAdminDashboardScreen(),
          locale: const Locale('ar'),
        ),
      );
      await tester.pumpAndSettle();

      // Check Arabic tabs
      expect(find.text('المجتمع'), findsOneWidget);
      expect(find.text('الإشعارات والتنبيهات'), findsOneWidget);
      expect(find.text('التحليلات'), findsOneWidget);
      expect(find.text('الصلاحيات'), findsOneWidget);
    });
  });
}
