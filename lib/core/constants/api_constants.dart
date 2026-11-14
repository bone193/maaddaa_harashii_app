/// API Endpoints and Configuration matching Document 4 (API Specification)
class ApiConstants {
  // Base URL (Configurable per environment: dev, staging, prod)
  static const String baseUrl = 'https://api.maaddaaharashii.org/v1';

  // Auth Endpoints (Doc 4, Section 3)
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String verifyOtp = '/auth/verify-otp';
  static const String refreshToken = '/auth/refresh';
  static const String profile = '/auth/profile';

  // Academic & Courses Endpoints (Doc 4, Section 4)
  static const String academicYears = '/academic-years';
  static const String courses = '/courses';
  static const String monthlyLessons = '/lessons/monthly';
  static const String lessonDetail = '/lessons';

  // Subscription & Payments (Doc 4, Section 5)
  static const String subscriptionPlan = '/subscriptions/current-plan';
  static const String subscriptionStatus = '/subscriptions/status';
  static const String submitPaymentProof = '/subscriptions/payment-receipt';

  // Q&A Endpoints (Doc 4, Section 6)
  static const String questions = '/qa/questions';
  static const String submitQuestion = '/qa/questions/submit';
  static const String questionAnswers = '/qa/answers';

  // Examinations (Doc 4, Section 7)
  static const String exams = '/exams';
  static const String submitExam = '/exams/submit';
  static const String examResults = '/exams/results';
  static const String studentRankings = '/exams/rankings';

  // Notifications (Doc 4, Section 8)
  static const String notifications = '/notifications';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}
