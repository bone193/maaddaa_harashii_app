class AdminOverviewModel {
  final int students;
  final int teachers;
  final int courses;
  final int lessons;
  final int publishedLessons;
  final int freeLessons;
  final int pendingPayments;
  final int activeSubscriptions;
  final int pendingSubscriptions;
  final int expiredSubscriptions;
  final double approvedRevenue;

  const AdminOverviewModel({
    required this.students,
    required this.teachers,
    required this.courses,
    required this.lessons,
    required this.publishedLessons,
    required this.freeLessons,
    required this.pendingPayments,
    required this.activeSubscriptions,
    required this.pendingSubscriptions,
    required this.expiredSubscriptions,
    required this.approvedRevenue,
  });
}
