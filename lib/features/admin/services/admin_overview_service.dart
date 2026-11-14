import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../models/admin_overview_model.dart';

class AdminOverviewService {
  SupabaseClient? get _client => SupabaseConfig.client;

  Future<AdminOverviewModel?> load() async {
    final client = _client;
    if (!SupabaseConfig.isConfigured || client == null) return null;

    try {
      final profiles = await client.from('profiles').select('role');
      final courses = await client.from('courses').select('id');
      final lessons = await client.from('lessons').select('id, publication_status, access_level');
      final subscriptions = await client.from('annual_subscriptions').select('status, expiry_date');
      final payments = await client.from('payments').select('amount, status');

      int countStatus(String status) => subscriptions
          .where((row) => row['status']?.toString() == status)
          .length;
      final now = DateTime.now().toUtc();
      final activeSubscriptions = subscriptions.where((row) {
        final expiry = DateTime.tryParse(row['expiry_date']?.toString() ?? '')?.toUtc();
        return row['status']?.toString() == 'approved' &&
            expiry != null && expiry.isAfter(now);
      }).length;
      final approvedRevenue = payments
          .where((row) => row['status']?.toString() == 'approved')
          .fold<double>(0, (sum, row) => sum + ((row['amount'] as num?)?.toDouble() ?? 0));

      return AdminOverviewModel(
        students: profiles.where((row) => row['role'] == 'student').length,
        teachers: profiles.where((row) => row['role'] == 'teacher').length,
        courses: courses.length,
        lessons: lessons.length,
        publishedLessons: lessons.where((row) => row['publication_status'] == 'published').length,
        freeLessons: lessons.where((row) => row['access_level'] != 'subscription_required').length,
        pendingPayments: payments.where((row) => row['status'] == 'pending').length,
        activeSubscriptions: activeSubscriptions,
        pendingSubscriptions: countStatus('pending'),
        expiredSubscriptions: countStatus('expired'),
        approvedRevenue: approvedRevenue,
      );
    } catch (_) {
      // An unavailable dashboard must show an unavailable state, not invented metrics.
      return null;
    }
  }
}
