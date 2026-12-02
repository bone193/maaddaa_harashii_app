import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('lesson RPC enforces current scope and server-owned paid entitlements', () {
    final migration = File(
      'supabase/migrations/20261127223000_student_lesson_academic_year_authorization.sql',
    ).readAsStringSync();

    expect(migration, contains("publication_status = 'published'"));
    expect(
      migration,
      contains('ADD COLUMN IF NOT EXISTS academic_year_id UUID'),
    );
    expect(migration, contains('v_profile.account_status IS DISTINCT FROM'));
    expect(
      migration,
      contains(
        'v_profile.academic_year_id IS DISTINCT FROM v_required_academic_year_id',
      ),
    );
    expect(
      migration,
      contains('v_lesson.academic_year_id,\n        v_course.academic_year_id'),
    );
    expect(migration, contains('academic_year.name'));
    expect(
      migration,
      contains(
        'v_profile.academic_level_id IS DISTINCT FROM v_course.academic_level_id',
      ),
    );
    expect(
      migration,
      contains('public.has_active_annual_subscription(v_user_id)'),
    );
    expect(migration, contains('public.has_active_teaching_assignment('));
    expect(migration, contains("'content_text', v_lesson.content_text"));
    expect(migration, contains("'storage_path', v_lesson.storage_path"));
    expect(migration, contains("'external_url', v_lesson.external_url"));
    expect(
      migration,
      contains('CREATE TABLE IF NOT EXISTS public.student_lesson_entitlements'),
    );
    expect(
      migration,
      contains('CREATE UNIQUE INDEX idx_student_lesson_entitlements_active'),
    );
    expect(
      migration,
      contains('REVOKE ALL ON TABLE public.student_lesson_entitlements'),
    );
    expect(
      migration,
      isNot(contains('CREATE POLICY "Admins manage lesson entitlements"')),
    );
    expect(
      migration,
      contains('ON CONFLICT (student_id, lesson_id) WHERE revoked_at IS NULL'),
    );
    expect(
      migration,
      contains('trg_revoke_entitlements_on_student_scope_change'),
    );
    expect(
      migration,
      contains('trg_revoke_entitlements_on_lesson_archive'),
    );
    expect(migration, contains("NEW.publication_status = 'archived'"));
    expect(migration, contains('CREATE OR REPLACE FUNCTION public.can_access_lesson_media('));
    expect(migration, contains('PERFORM public.get_lesson_secure_content(v_lesson_id)'));
    expect(migration, contains('lesson.storage_path = p_object_name'));
  });

  test('security reconciliation revokes protected lesson column grants', () {
    final migration = File(
      'supabase/migrations/20261129120000_active_admin_and_security_reconciliation.sql',
    ).readAsStringSync();

    expect(
      migration,
      contains(
        'REVOKE SELECT (content_text, storage_path, external_url)\n'
        '      ON TABLE public.lessons FROM PUBLIC, anon, authenticated',
      ),
    );
    expect(migration, contains('GRANT SELECT ('));
    expect(migration, contains('public.is_admin()'));
    expect(migration, contains("COALESCE(account_status, 'active') = 'active'"));
  });
}
