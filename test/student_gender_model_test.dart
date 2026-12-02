import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/models/student_profile_model.dart';

void main() {
  group('StudentProfileModel gender', () {
    test('reads and serializes the selected registration value', () {
      final student = StudentProfileModel.fromJson({
        'id': 'student-1',
        'full_name': 'Test Student',
        'phone_number': '0911000000',
        'gender': 'female',
      });

      expect(student.gender, 'female');
      expect(student.toJson()['gender'], 'female');
      expect(student.copyWith(gender: 'male').gender, 'male');
    });

    test('keeps existing profiles without gender readable', () {
      final student = StudentProfileModel.fromJson({
        'id': 'legacy-student',
        'full_name': 'Legacy Student',
        'phone_number': '0911000001',
      });

      expect(student.gender, isNull);
      expect(student.toJson()['gender'], isNull);
    });
  });
}
