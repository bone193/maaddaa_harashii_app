import 'lesson_model.dart';

class CourseModel {
  final String id;
  final String academicLevelId;
  /// Stable database identity for the academic year assigned to this course.
  /// Kept nullable so older course rows that only have `academic_year` remain
  /// readable while the database rollout is being reconciled.
  final String? academicYearId;
  final String title;
  final String instructor;
  final String description;
  final String academicYear;
  final int monthIndex;
  final String category;
  final bool isProtected;
  final bool isActive;
  final int displayOrder;
  final String? coverImageUrl;
  final int totalMonths;
  final List<int>? _explicitAvailableMonths;
  final List<LessonModel> lessons;
  final Map<String, String>? localizedTitles;
  final Map<String, String>? localizedDescriptions;

  CourseModel({
    required this.id,
    this.academicLevelId = '',
    this.academicYearId,
    required this.title,
    required this.instructor,
    required this.description,
    required this.academicYear,
    required this.monthIndex,
    required this.category,
    this.isProtected = true,
    this.isActive = true,
    this.displayOrder = 1,
    this.coverImageUrl,
    this.totalMonths = 6,
    List<int>? availableMonths,
    this.lessons = const [],
    this.localizedTitles,
    this.localizedDescriptions,
  }) : _explicitAvailableMonths = availableMonths;

  bool hasContentForLanguage(String langCode) {
    if (langCode == 'om') return true;
    return localizedTitles != null && localizedTitles!.containsKey(langCode);
  }

  String getLocalizedTitle(String langCode) {
    if (localizedTitles != null && localizedTitles!.containsKey(langCode)) {
      return localizedTitles![langCode]!;
    }
    return title;
  }

  String getLocalizedDescription(String langCode) {
    if (localizedDescriptions != null && localizedDescriptions!.containsKey(langCode)) {
      return localizedDescriptions![langCode]!;
    }
    return description;
  }

  int get totalLessonsCount => lessons.length;
  int get completedLessonsCount => lessons.where((l) => l.isCompleted).length;
  double get progressPercentage =>
      totalLessonsCount == 0 ? 0.0 : (completedLessonsCount / totalLessonsCount);
  bool get isCourseCompleted =>
      totalLessonsCount > 0 && completedLessonsCount == totalLessonsCount;

  List<int> get availableMonths {
    final explicit = _explicitAvailableMonths;
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }
    final m = lessons.map((l) => l.monthNumber).toSet().toList()..sort();
    return m.isEmpty ? List.generate(totalMonths, (i) => i + 1) : m;
  }

  List<LessonModel> lessonsForMonth(int month) {
    final list = lessons.where((l) => l.monthNumber == month).toList();
    list.sort((a, b) => a.lessonNumber.compareTo(b.lessonNumber));
    return list;
  }

  CourseModel copyWith({
    String? id,
    String? academicLevelId,
    String? academicYearId,
    String? title,
    String? instructor,
    String? description,
    String? academicYear,
    int? monthIndex,
    String? category,
    bool? isProtected,
    bool? isActive,
    int? displayOrder,
    String? coverImageUrl,
    int? totalMonths,
    List<LessonModel>? lessons,
  }) {
    return CourseModel(
      id: id ?? this.id,
      academicLevelId: academicLevelId ?? this.academicLevelId,
      academicYearId: academicYearId ?? this.academicYearId,
      title: title ?? this.title,
      instructor: instructor ?? this.instructor,
      description: description ?? this.description,
      academicYear: academicYear ?? this.academicYear,
      monthIndex: monthIndex ?? this.monthIndex,
      category: category ?? this.category,
      isProtected: isProtected ?? this.isProtected,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      totalMonths: totalMonths ?? this.totalMonths,
      lessons: lessons ?? this.lessons,
    );
  }

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id']?.toString() ?? '',
      academicLevelId: json['academic_level_id']?.toString() ??
          json['academicLevelId']?.toString() ??
          '',
      academicYearId: json['academic_year_id']?.toString() ??
          json['academicYearId']?.toString(),
      title: json['title'] as String? ?? '',
      instructor:
          json['instructor'] as String? ?? 'Sheikh Dawid Mohammed Shune',
      description: json['description'] as String? ?? '',
      academicYear: json['academic_year'] as String? ??
          json['academicYear'] as String? ??
          '2026/2027',
      monthIndex: (json['month_index'] as num?)?.toInt() ??
          (json['monthIndex'] as num?)?.toInt() ??
          1,
      category: json['category'] as String? ?? 'Aqiidaa fi Fiqhii',
      isProtected: json['is_protected'] as bool? ??
          json['isProtected'] as bool? ??
          true,
      isActive: json['is_active'] as bool? ?? true,
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 1,
      coverImageUrl: json['cover_image_url'] as String? ??
          json['coverImageUrl'] as String?,
      totalMonths: (json['total_months'] as num?)?.toInt() ?? 6,
      lessons: (json['lessons'] as List<dynamic>?)
              ?.map((l) => LessonModel.fromJson(l as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'academic_level_id': academicLevelId,
      if (academicYearId != null) 'academic_year_id': academicYearId,
      'title': title,
      'instructor': instructor,
      'description': description,
      'academic_year': academicYear,
      'month_index': monthIndex,
      'category': category,
      'is_protected': isProtected,
      'is_active': isActive,
      'display_order': displayOrder,
      if (coverImageUrl != null) 'cover_image_url': coverImageUrl,
      'total_months': totalMonths,
      'lessons': lessons.map((l) => l.toJson()).toList(),
    };
  }
}
