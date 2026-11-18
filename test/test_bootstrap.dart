import 'package:maaddaa_harashii_app/core/config/supabase_config.dart';
import 'package:maaddaa_harashii_app/core/models/lesson_model.dart';

/// Enables explicit in-memory fixtures for tests that exercise UI/service
/// behavior without a Supabase connection. Production code never calls this.
void enableDemoFixturesForTest() {
  SupabaseConfig.enableDemoDataForTesting();
}

LessonModel testLessonMetadata([String id = 'l_01_1']) {
  return LessonModel(
    id: id,
    courseId: 'course_01',
    title: 'Test lesson',
    description: 'Test metadata',
    lessonNumber: 1,
    contentType: LessonContentType.text,
    duration: '10:00',
    accessLevel: LessonAccessLevel.subscriptionRequired,
  );
}
