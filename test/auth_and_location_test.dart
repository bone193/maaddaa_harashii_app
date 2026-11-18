import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/models/academic_year_model.dart';
import 'package:maaddaa_harashii_app/core/models/kebele_model.dart';
import 'package:maaddaa_harashii_app/core/models/user_model.dart';
import 'package:maaddaa_harashii_app/core/models/village_model.dart';
import 'package:maaddaa_harashii_app/features/auth/providers/auth_provider.dart';
import 'package:maaddaa_harashii_app/features/auth/services/location_service.dart';
import 'package:maaddaa_harashii_app/features/auth/services/supabase_auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'test_bootstrap.dart';

void main() {
  enableDemoFixturesForTest();
  group('Location Models & Service Tests', () {
    test('Academic year model preserves authoritative period metadata', () {
      final year = AcademicYearModel.fromJson({
        'id': 'year-1',
        'name': '2026/2027',
        'start_date': '2026-09-01',
        'end_date': '2027-08-31',
        'is_active': true,
      });

      expect(year.id, 'year-1');
      expect(year.name, '2026/2027');
      expect(year.isActive, isTrue);
      expect(year.hasValidDateRange, isTrue);
      expect(year.toJson()['start_date'], contains('2026-09-01'));
    });

    test('Kebele and Village models parse JSON properly', () {
      final kebeleJson = {'id': 'k1', 'name': 'Ganda 01', 'is_active': true};
      final kebele = KebeleModel.fromJson(kebeleJson);
      expect(kebele.id, 'k1');
      expect(kebele.name, 'Ganda 01');
      expect(kebele.isActive, true);

      final villageJson = {
        'id': 'v1',
        'kebele_id': 'k1',
        'name': 'Mandhee A',
        'is_active': true,
      };
      final village = VillageModel.fromJson(villageJson);
      expect(village.id, 'v1');
      expect(village.kebeleId, 'k1');
      expect(village.name, 'Mandhee A');
      expect(village.isActive, true);
    });

    test(
      'Dependent Village filtering: only returns villages of selected Kebele',
      () async {
        final service = LocationService();
        final kebeles = await service.getActiveKebeles();
        expect(kebeles.isNotEmpty, true);

        final kebele1 = kebeles.first;
        final villagesK1 = await service.getActiveVillages(kebele1.id);
        expect(villagesK1.isNotEmpty, true);

        for (final v in villagesK1) {
          expect(v.kebeleId, kebele1.id);
        }

        // Querying with empty or nonexistent kebele returns empty list
        final emptyVillages = await service.getActiveVillages('nonexistent-id');
        expect(emptyVillages.isEmpty, true);
      },
    );
  });

  group('Authentication Phone Formatting Tests', () {
    test('Ethiopian phone numbers format correctly for Supabase Auth', () {
      expect(
        SupabaseAuthService.formatPhoneNumber('0911223344'),
        '+251911223344',
      );
      expect(
        SupabaseAuthService.formatPhoneNumber('0712345678'),
        '+251712345678',
      );
      expect(
        SupabaseAuthService.formatPhoneNumber('+251911223344'),
        '+251911223344',
      );
      expect(
        SupabaseAuthService.formatPhoneNumber('0911-22-33-44'),
        '+251911223344',
      );
    });

    test('Ethiopian phone validation rejects malformed values', () {
      expect(SupabaseAuthService.isValidEthiopianPhone('0911223344'), isTrue);
      expect(
        SupabaseAuthService.isValidEthiopianPhone('+251911223344'),
        isTrue,
      );
      expect(SupabaseAuthService.isValidEthiopianPhone('0712345678'), isTrue);
      expect(SupabaseAuthService.isValidEthiopianPhone('0811223344'), isFalse);
      expect(SupabaseAuthService.isValidEthiopianPhone('09112233'), isFalse);
    });

    test(
      'Phone-only password recovery does not claim an unavailable reset',
      () async {
        expect(
          await SupabaseAuthService().requestPasswordReset('0911223344'),
          isFalse,
        );
      },
    );

    test(
      'Legacy role registration cannot create a local privileged user',
      () async {
        final provider = AuthProvider();
        final success = await provider.register(
          fullName: 'Test Admin',
          phoneNumber: '0911223344',
          password: 'password123',
          role: UserRole.admin,
        );

        expect(success, isFalse);
        expect(provider.isVisitor, isTrue);
        expect(provider.currentUser?.role, UserRole.visitor);
        provider.dispose();
      },
    );

    test('Login fails closed when Supabase is not configured', () async {
      if (SupabaseConfig.isConfigured) return;

      final result = await SupabaseAuthService().login(
        phoneNumber: '0911223344',
        password: 'not-a-real-password',
      );
      expect(result.success, isFalse);
      expect(result.user, isNull);
      expect(result.errorMessage, isNot(contains('not-a-real-password')));
    });
  });
}
