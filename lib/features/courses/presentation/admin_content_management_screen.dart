import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/services/location_service.dart';
import '../providers/courses_provider.dart';
import '../services/lesson_media_upload_rules.dart';
import 'lesson_details_screen.dart';
import 'monthly_curriculum_screen.dart';

class AdminContentManagementScreen extends StatefulWidget {
  const AdminContentManagementScreen({super.key});

  @override
  State<AdminContentManagementScreen> createState() =>
      _AdminContentManagementScreenState();
}

class _AdminContentManagementScreenState
    extends State<AdminContentManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Course search & filters
  final TextEditingController _courseSearchCtrl = TextEditingController();
  String _courseLevelFilter = 'ALL';
  String _courseStatusFilter = 'ALL'; // ALL, ACTIVE, ARCHIVED

  // Lesson search & filters
  final TextEditingController _lessonSearchCtrl = TextEditingController();
  String _lessonCourseFilter = 'ALL';
  PublicationStatus? _lessonStatusFilter;
  LessonAccessLevel? _lessonAccessFilter;

  // Bulk lesson selection
  bool _isBulkSelectMode = false;
  final Set<String> _selectedLessonIds = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final isAdmin =
          context.read<AuthProvider>().currentUser?.isAdmin ?? false;
      context.read<CoursesProvider>().loadAcademicData(isAdmin: isAdmin);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _courseSearchCtrl.dispose();
    _lessonSearchCtrl.dispose();
    super.dispose();
  }

  String _accessLevelLabel(LessonAccessLevel level) {
    switch (level) {
      case LessonAccessLevel.publicFree:
        return 'Public free';
      case LessonAccessLevel.authenticatedFree:
        return 'Signed-in students free';
      case LessonAccessLevel.subscriptionRequired:
        return 'Approved subscription required';
    }
  }

  String _levelNameFor(CoursesProvider prov, String levelId) {
    for (final lvl in prov.academicLevels) {
      if (lvl.id == levelId) return lvl.name;
    }
    return levelId.isEmpty ? 'Unassigned' : levelId;
  }

  Future<void> _showCourseFormModal(
    BuildContext context,
    AppLocalizations loc, {
    CourseModel? existing,
  }) async {
    final coursesProv = context.read<CoursesProvider>();
    List<AcademicYearModel> academicYears = [];
    try {
      academicYears = await LocationService().getActiveAcademicYears();
    } catch (_) {}
    if (!context.mounted) return;

    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final coverCtrl = TextEditingController(
      text: existing?.coverImageUrl ?? '',
    );
    final academicYearCtrl = TextEditingController(
      text: existing?.academicYear ?? '2026/2027',
    );
    final instructorCtrl = TextEditingController(
      text: existing?.instructor ?? 'Sheikh Dawid Mohammed Shune',
    );
    String selectedLevelId = existing?.academicLevelId.isNotEmpty == true
        ? existing!.academicLevelId
        : (coursesProv.academicLevels.isNotEmpty
              ? coursesProv.academicLevels.first.id
              : 'al_01');
    bool isActive = existing?.isActive ?? true;
    AcademicYearModel? selectedAcademicYear = academicYears.isNotEmpty
        ? academicYears.firstWhere(
            (y) =>
                y.id == existing?.academicYearId ||
                y.name == existing?.academicYear,
            orElse: () => academicYears.first,
          )
        : null;
    String? formError;
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(modalCtx).size.height * 0.85,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          isEdit ? 'Edit Course' : loc.translate('addCourse'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(modalCtx),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Mata duree Koorsii (Title) *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: instructorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Barsiisaa (Instructor)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: coursesProv.academicLevels
                                  .any((l) => l.id == selectedLevelId)
                              ? selectedLevelId
                              : null,
                          decoration: InputDecoration(
                            labelText: loc.translate('academicLevelHeader'),
                            border: const OutlineInputBorder(),
                          ),
                          items: coursesProv.academicLevels.map((lvl) {
                            return DropdownMenuItem(
                              value: lvl.id,
                              child: Text(
                                lvl.name,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() => selectedLevelId = val);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        if (academicYears.isNotEmpty)
                          DropdownButtonFormField<AcademicYearModel>(
                            value: selectedAcademicYear,
                            decoration: const InputDecoration(
                              labelText: 'Bara barnootaa (Academic year)',
                              border: OutlineInputBorder(),
                            ),
                            items: academicYears.map((year) {
                              return DropdownMenuItem(
                                value: year,
                                child: Text(
                                  year.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) => setModalState(
                              () => selectedAcademicYear = value,
                            ),
                          ),
                        if (academicYears.isNotEmpty)
                          const SizedBox(height: 10),
                        if (academicYears.isEmpty)
                          TextField(
                            controller: academicYearCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Bara barnootaa (e.g. 2026/2027) *',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        if (academicYears.isEmpty) const SizedBox(height: 10),
                        TextField(
                          controller: coverCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Cover Image URL (Optional)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: descCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Ibsa Koorsii (Description)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: isActive,
                          onChanged: (v) => setModalState(() => isActive = v),
                          title: Text(
                            isActive
                                ? 'Active / Published to Students'
                                : 'Draft / Archived (Hidden)',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                        if (formError != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            formError!,
                            style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  final academicYear =
                                      selectedAcademicYear?.name ??
                                      academicYearCtrl.text.trim();
                                  if (titleCtrl.text.trim().isEmpty ||
                                      academicYear.isEmpty) {
                                    setModalState(
                                      () => formError =
                                          'Maaloo mata duree fi bara barnootaa guutaa.',
                                    );
                                    return;
                                  }
                                  setModalState(() {
                                    isSaving = true;
                                    formError = null;
                                  });

                                  final levelCourses = coursesProv.courses
                                      .where(
                                        (c) =>
                                            c.academicLevelId == selectedLevelId,
                                      )
                                      .toList();
                                  final nextOrder = levelCourses.fold<int>(
                                        0,
                                        (max, c) => c.displayOrder > max
                                            ? c.displayOrder
                                            : max,
                                      ) +
                                      1;

                                  bool ok;
                                  if (isEdit) {
                                    ok = await coursesProv.adminUpdateCourse(
                                      existing.copyWith(
                                        academicLevelId: selectedLevelId,
                                        academicYearId:
                                            selectedAcademicYear?.id,
                                        title: titleCtrl.text.trim(),
                                        instructor: instructorCtrl.text.trim(),
                                        description: descCtrl.text.trim(),
                                        academicYear: academicYear,
                                        coverImageUrl:
                                            coverCtrl.text.trim().isEmpty
                                            ? null
                                            : coverCtrl.text.trim(),
                                        isActive: isActive,
                                      ),
                                    );
                                  } else {
                                    final newCourse = CourseModel(
                                      id: 'c_${DateTime.now().millisecondsSinceEpoch}',
                                      academicLevelId: selectedLevelId,
                                      academicYearId: selectedAcademicYear?.id,
                                      title: titleCtrl.text.trim(),
                                      instructor: instructorCtrl.text.trim(),
                                      description: descCtrl.text.trim(),
                                      academicYear: academicYear,
                                      monthIndex: 1,
                                      category: 'Aqiidaa fi Fiqhii',
                                      isActive: isActive,
                                      displayOrder: nextOrder,
                                      coverImageUrl:
                                          coverCtrl.text.trim().isEmpty
                                          ? null
                                          : coverCtrl.text.trim(),
                                    );
                                    ok = await coursesProv.adminAddCourse(
                                      newCourse,
                                    );
                                  }

                                  if (modalCtx.mounted) {
                                    Navigator.of(modalCtx).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          ok
                                              ? (isEdit
                                                    ? 'Koorsiin haaromfameera!'
                                                    : loc.translate(
                                                        'courseAddedSuccess',
                                                      ))
                                              : 'Rakkoon uumameera. Deebisaa yaalaa.',
                                        ),
                                      ),
                                    );
                                  }
                                },
                          child: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(loc.translate('submit')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showMoveCourseLevelDialog(
    BuildContext context,
    CourseModel course,
    CoursesProvider coursesProv,
  ) async {
    String selectedLevel = course.academicLevelId;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Move Course to Level'),
          content: DropdownButtonFormField<String>(
            value: coursesProv.academicLevels
                    .any((l) => l.id == selectedLevel)
                ? selectedLevel
                : null,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: coursesProv.academicLevels
                .map(
                  (l) => DropdownMenuItem(
                    value: l.id,
                    child: Text(l.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: (v) {
              if (v != null) setDialogState(() => selectedLevel = v);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final ok = await coursesProv.adminMoveCourseToLevel(
                  courseId: course.id,
                  targetLevelId: selectedLevel,
                );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? 'Koorsiin gara sadarkaa haaraatti siiqfameera.'
                            : 'Siiquun hin milkoofne.',
                      ),
                    ),
                  );
                }
              },
              child: const Text('Move'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteCourse(
    BuildContext context,
    CourseModel course,
    CoursesProvider coursesProv,
  ) async {
    final hasLessons = course.lessons.isNotEmpty;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(hasLessons ? 'Archive or Delete Course?' : 'Delete Course?'),
        content: Text(
          hasLessons
              ? 'Koorsiin kun darsiilee ${course.lessons.length} qaba. Archive gochuun seenaa barattootaa eeguu ykn guutummaatti haquu dandeessu.'
              : 'Koorsii "${course.title}" guutummaatti haquu barbaadduu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          if (hasLessons)
            OutlinedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await coursesProv.adminSetCourseActive(course.id, false);
              },
              child: const Text('Archive Safely'),
            ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await coursesProv.adminDeleteCourse(course.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? 'Koorsiin haqameera.' : 'Haquun hin milkoofne.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showLessonFormModal(
    BuildContext context,
    AppLocalizations loc, {
    LessonModel? existing,
  }) {
    final coursesProv = context.read<CoursesProvider>();
    if (coursesProv.courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dursa koorsiin jiraachuu qaba.')),
      );
      return;
    }

    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final contentTextCtrl = TextEditingController(
      text: existing?.contentText ?? '',
    );
    final externalUrlCtrl = TextEditingController(
      text: existing?.externalUrl ?? '',
    );
    final durationCtrl = TextEditingController(
      text: existing?.duration ?? '30:00',
    );

    String selectedCourseId = existing?.courseId ?? coursesProv.courses.first.id;
    int selectedMonth = existing?.monthNumber ?? 1;
    LessonContentType selectedType =
        existing?.contentType ?? LessonContentType.audio;
    LessonAccessLevel selectedAccessLevel =
        existing?.accessLevel ?? LessonAccessLevel.subscriptionRequired;
    PublicationStatus selectedStatus =
        existing?.publicationStatus ?? PublicationStatus.published;
    PlatformFile? selectedFile;
    bool removeExistingMedia = false;
    bool isSaving = false;
    String? formError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(modalCtx).size.height * 0.85,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          isEdit ? 'Edit Lesson' : loc.translate('addLesson'),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(modalCtx),
                          ),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: coursesProv.courses
                                  .any((c) => c.id == selectedCourseId)
                              ? selectedCourseId
                              : coursesProv.courses.first.id,
                          decoration: const InputDecoration(
                            labelText: 'Koorsii (Course)',
                            border: OutlineInputBorder(),
                          ),
                          items: coursesProv.courses.map((c) {
                            return DropdownMenuItem(
                              value: c.id,
                              child: Text(
                                c.title,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() => selectedCourseId = val);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<int>(
                                isExpanded: true,
                                value: selectedMonth,
                                decoration: InputDecoration(
                                  labelText: loc.translate('monthNumber'),
                                  border: const OutlineInputBorder(),
                                ),
                                items: List.generate(6, (i) => i + 1).map((m) {
                                  return DropdownMenuItem(
                                    value: m,
                                    child: Text('Ji\'a $m'),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() => selectedMonth = val);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<LessonContentType>(
                                isExpanded: true,
                                value: selectedType,
                                decoration: InputDecoration(
                                  labelText: loc.translate('selectContentType'),
                                  border: const OutlineInputBorder(),
                                ),
                                items: LessonContentType.values.map((t) {
                                  return DropdownMenuItem(
                                    value: t,
                                    child: Text(
                                      t.name.toUpperCase(),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setModalState(() {
                                      selectedType = val;
                                      selectedFile = null;
                                    });
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<LessonAccessLevel>(
                                isExpanded: true,
                                value: selectedAccessLevel,
                                decoration: const InputDecoration(
                                  labelText: 'Access policy',
                                  border: OutlineInputBorder(),
                                ),
                                items: LessonAccessLevel.values.map((level) {
                                  return DropdownMenuItem(
                                    value: level,
                                    child: Text(
                                      _accessLevelLabel(level),
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setModalState(
                                      () => selectedAccessLevel = value,
                                    );
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: DropdownButtonFormField<PublicationStatus>(
                                isExpanded: true,
                                value: selectedStatus,
                                decoration: const InputDecoration(
                                  labelText: 'Status',
                                  border: OutlineInputBorder(),
                                ),
                                items: PublicationStatus.values.map((s) {
                                  return DropdownMenuItem(
                                    value: s,
                                    child: Text(s.name.toUpperCase()),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  if (value != null) {
                                    setModalState(() => selectedStatus = value);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: titleCtrl,
                          decoration: InputDecoration(
                            labelText: '${loc.translate('lessonTitle')} *',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: durationCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Yeroo (Duration e.g. 35:20)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: descCtrl,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: loc.translate('lessonDescription'),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: contentTextCtrl,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: loc.translate('contentText'),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        if (selectedType == LessonContentType.externalLink ||
                            selectedType == LessonContentType.video) ...[
                          const SizedBox(height: 10),
                          TextField(
                            controller: externalUrlCtrl,
                            decoration: const InputDecoration(
                              labelText: 'External / Video URL (Optional)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                        if (isEdit &&
                            existing.storagePath != null &&
                            existing.storagePath!.isNotEmpty &&
                            !removeExistingMedia) ...[
                          const SizedBox(height: 10),
                          ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                              side: BorderSide(color: AppColors.border(modalCtx)),
                            ),
                            leading: const Icon(Icons.attach_file_rounded),
                            title: Text(
                              existing.storagePath!.split('/').last,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFDC2626),
                              ),
                              onPressed: () => setModalState(
                                () => removeExistingMedia = true,
                              ),
                            ),
                          ),
                        ],
                        if (selectedType != LessonContentType.text &&
                            selectedType != LessonContentType.externalLink) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.attach_file_rounded),
                            label: Text(
                              selectedFile == null
                                  ? (isEdit
                                        ? 'Faayila haaraa jijjiiri (Optional)'
                                        : 'Faayila PDF/audio/video filadhu')
                                  : selectedFile!.name,
                            ),
                            onPressed: () async {
                              final result = await FilePicker.platform.pickFiles(
                                withData: true,
                                type: FileType.custom,
                                allowedExtensions:
                                    LessonMediaUploadRules.allowedExtensions(
                                      selectedType,
                                    ),
                              );
                              if (result != null &&
                                  result.files.single.bytes != null &&
                                  result.files.single.bytes!.isNotEmpty &&
                                  modalCtx.mounted) {
                                final file = result.files.single;
                                if (!LessonMediaUploadRules.isFileSizeValid(
                                  file.bytes!.length,
                                )) {
                                  setModalState(
                                    () => formError =
                                        'Guddinni faayilaa 50MB ol ta\'uu hin qabu.',
                                  );
                                  return;
                                }
                                setModalState(() {
                                  selectedFile = file;
                                  formError = null;
                                });
                              }
                            },
                          ),
                        ],
                        if (formError != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            formError!,
                            style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontSize: 12,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  if (titleCtrl.text.trim().isEmpty) {
                                    setModalState(
                                      () => formError =
                                          'Mata dureen darsii dirqama.',
                                    );
                                    return;
                                  }

                                  if (isEdit) {
                                    setModalState(() => isSaving = true);
                                    if (removeExistingMedia &&
                                        existing.storagePath != null) {
                                      await coursesProv.adminRemoveLessonMedia(
                                        existing.id,
                                        existing.storagePath,
                                      );
                                    }
                                    final updated = existing.copyWith(
                                      courseId: selectedCourseId,
                                      title: titleCtrl.text.trim(),
                                      description: descCtrl.text.trim(),
                                      monthNumber: selectedMonth,
                                      contentType: selectedType,
                                      contentText: contentTextCtrl.text.trim(),
                                      externalUrl:
                                          externalUrlCtrl.text.trim().isEmpty
                                          ? null
                                          : externalUrlCtrl.text.trim(),
                                      duration: durationCtrl.text.trim(),
                                      publicationStatus: selectedStatus,
                                      accessLevel: selectedAccessLevel,
                                    );
                                    final ok = await coursesProv
                                        .adminUpdateLesson(updated);
                                    if (ok && selectedFile?.bytes != null) {
                                      await coursesProv.adminUploadLessonFile(
                                        lessonId: existing.id,
                                        fileName: selectedFile!.name,
                                        bytes: selectedFile!.bytes!,
                                      );
                                    }
                                    if (modalCtx.mounted) {
                                      Navigator.of(modalCtx).pop();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? 'Darsiin haaromfameera!'
                                                : 'Haaromsuun hin milkoofne.',
                                          ),
                                        ),
                                      );
                                    }
                                    return;
                                  }

                                  final needsFile =
                                      LessonMediaUploadRules.requiresUploadedFile(
                                        selectedType,
                                      );
                                  if (needsFile &&
                                      (selectedFile?.bytes == null ||
                                          selectedFile!.bytes!.isEmpty ||
                                          !LessonMediaUploadRules.fileMatchesType(
                                            selectedType,
                                            selectedFile!.name,
                                          ))) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          loc.translate(
                                            'lessonMediaFileRequired',
                                          ),
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  setModalState(() => isSaving = true);

                                  final selectedCourse = coursesProv.courses
                                      .firstWhere(
                                        (course) =>
                                            course.id == selectedCourseId,
                                      );
                                  final nextLessonNumber =
                                      selectedCourse.lessons
                                          .where(
                                            (lesson) =>
                                                lesson.monthNumber ==
                                                selectedMonth,
                                          )
                                          .fold<int>(
                                            0,
                                            (highest, lesson) =>
                                                lesson.lessonNumber > highest
                                                ? lesson.lessonNumber
                                                : highest,
                                          ) +
                                      1;

                                  final newLesson = LessonModel(
                                    id: 'l_${DateTime.now().millisecondsSinceEpoch}',
                                    courseId: selectedCourseId,
                                    title: titleCtrl.text.trim(),
                                    description: descCtrl.text.trim(),
                                    monthNumber: selectedMonth,
                                    lessonNumber: nextLessonNumber,
                                    contentType: selectedType,
                                    contentText: contentTextCtrl.text.trim(),
                                    externalUrl:
                                        externalUrlCtrl.text.trim().isEmpty
                                        ? null
                                        : externalUrlCtrl.text.trim(),
                                    duration: durationCtrl.text.trim(),
                                    publicationStatus: needsFile
                                        ? PublicationStatus.draft
                                        : selectedStatus,
                                    accessLevel: selectedAccessLevel,
                                    publishedAt:
                                        (!needsFile &&
                                            selectedStatus ==
                                                PublicationStatus.published)
                                        ? DateTime.now()
                                        : null,
                                  );

                                  final insertedLessonId = await coursesProv
                                      .adminCreateLesson(newLesson);
                                  if (insertedLessonId == null) {
                                    if (modalCtx.mounted) {
                                      setModalState(() => isSaving = false);
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            loc.translate('lessonAddFailed'),
                                          ),
                                        ),
                                      );
                                    }
                                    return;
                                  }
                                  if (needsFile &&
                                      selectedFile?.bytes != null) {
                                    final uploaded = await coursesProv
                                        .adminUploadLessonFile(
                                          lessonId: insertedLessonId,
                                          fileName: selectedFile!.name,
                                          bytes: selectedFile!.bytes!,
                                        );
                                    if (!uploaded) {
                                      if (modalCtx.mounted) {
                                        Navigator.of(modalCtx).pop();
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  loc.translate(
                                                    'lessonMediaUploadFailed',
                                                  ),
                                                ),
                                              ),
                                            );
                                      }
                                      return;
                                    }
                                    if (selectedStatus ==
                                        PublicationStatus.published) {
                                      await coursesProv.adminToggleLessonStatus(
                                        insertedLessonId,
                                        PublicationStatus.published,
                                      );
                                    }
                                  }

                                  if (modalCtx.mounted) {
                                    Navigator.of(modalCtx).pop();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          loc.translate('lessonAddedSuccess'),
                                        ),
                                      ),
                                    );
                                  }
                                },
                          child: isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(loc.translate('saveLesson')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteLesson(
    BuildContext context,
    LessonModel lesson,
    CoursesProvider coursesProv,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Lesson?'),
        content: Text(
          'Darsii "${lesson.title}" haquu ykn Archive gochuu barbaadduu?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await coursesProv.adminToggleLessonStatus(
                lesson.id,
                PublicationStatus.archived,
              );
            },
            child: const Text('Archive'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await coursesProv.adminDeleteLesson(lesson.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? 'Darsiin haqameera.' : 'Haquun hin milkoofne.',
                    ),
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final coursesProv = context.watch<CoursesProvider>();
    final accent = AppColors.accent(context);

    // Strict role protection check
    if (authProv.currentUser?.role != UserRole.admin) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg(context),
        appBar: AppBar(title: Text(loc.translate('adminContentMgmt'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 64,
                  color: Color(0xFFDC2626),
                ),
                const SizedBox(height: 16),
                Text(
                  loc.translate('accessDeniedAdmin'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFFDC2626),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Filtered Courses
    final courseQuery = _courseSearchCtrl.text.trim().toLowerCase();
    final filteredCourses = coursesProv.courses.where((c) {
      if (_courseLevelFilter != 'ALL' &&
          c.academicLevelId != _courseLevelFilter) {
        return false;
      }
      if (_courseStatusFilter == 'ACTIVE' && !c.isActive) return false;
      if (_courseStatusFilter == 'ARCHIVED' && c.isActive) return false;
      if (courseQuery.isNotEmpty &&
          !c.title.toLowerCase().contains(courseQuery) &&
          !c.instructor.toLowerCase().contains(courseQuery)) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        final lvlCmp = a.academicLevelId.compareTo(b.academicLevelId);
        return lvlCmp != 0 ? lvlCmp : a.displayOrder.compareTo(b.displayOrder);
      });

    // Filtered Lessons
    final lessonQuery = _lessonSearchCtrl.text.trim().toLowerCase();
    final allLessonsWithCourse = <_LessonWithCourse>[];
    for (final c in coursesProv.courses) {
      if (_lessonCourseFilter != 'ALL' && c.id != _lessonCourseFilter) {
        continue;
      }
      final sortedLessons = List<LessonModel>.from(c.lessons)
        ..sort((a, b) {
          final m = a.monthNumber.compareTo(b.monthNumber);
          return m != 0 ? m : a.lessonNumber.compareTo(b.lessonNumber);
        });
      for (final l in sortedLessons) {
        if (_lessonStatusFilter != null &&
            l.publicationStatus != _lessonStatusFilter) {
          continue;
        }
        if (_lessonAccessFilter != null &&
            l.accessLevel != _lessonAccessFilter) {
          continue;
        }
        if (lessonQuery.isNotEmpty &&
            !l.title.toLowerCase().contains(lessonQuery) &&
            !c.title.toLowerCase().contains(lessonQuery)) {
          continue;
        }
        allLessonsWithCourse.add(_LessonWithCourse(lesson: l, course: c));
      }
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg(context),
      appBar: AppBar(
        title: Text(loc.translate('adminContentMgmt')),
        elevation: 0,
        actions: [
          if (_tabController.index == 1)
            IconButton(
              icon: Icon(
                _isBulkSelectMode
                    ? Icons.close_rounded
                    : Icons.checklist_rounded,
              ),
              tooltip: 'Bulk Select',
              onPressed: () {
                setState(() {
                  _isBulkSelectMode = !_isBulkSelectMode;
                  _selectedLessonIds.clear();
                });
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accent,
          tabs: [
            Tab(text: loc.translate('courses')),
            Tab(text: loc.translate('lessons')),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accent,
        foregroundColor: AppColors.isDark(context)
            ? const Color(0xFF060A14)
            : Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _tabController.index == 0
              ? loc.translate('addCourse')
              : loc.translate('addLesson'),
        ),
        onPressed: () {
          if (_tabController.index == 0) {
            _showCourseFormModal(context, loc);
          } else {
            _showLessonFormModal(context, loc);
          }
        },
      ),
      body: coursesProv.isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                // TAB 1: COURSES
                Column(
                  children: [
                    Container(
                      color: AppColors.cardBg(context),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          TextField(
                            controller: _courseSearchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search courses...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _courseSearchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _courseSearchCtrl.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                PopupMenuButton<String>(
                                  onSelected: (v) =>
                                      setState(() => _courseLevelFilter = v),
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'ALL',
                                      child: Text('All Levels'),
                                    ),
                                    ...coursesProv.academicLevels.map(
                                      (l) => PopupMenuItem(
                                        value: l.id,
                                        child: Text(l.name),
                                      ),
                                    ),
                                  ],
                                  child: Chip(
                                    label: Text(
                                      _courseLevelFilter == 'ALL'
                                          ? 'Level: All'
                                          : _levelNameFor(
                                              coursesProv,
                                              _courseLevelFilter,
                                            ),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ChoiceChip(
                                  label: const Text(
                                    'All',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  selected: _courseStatusFilter == 'ALL',
                                  onSelected: (_) => setState(
                                    () => _courseStatusFilter = 'ALL',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ChoiceChip(
                                  label: const Text(
                                    'Active',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  selected: _courseStatusFilter == 'ACTIVE',
                                  onSelected: (_) => setState(
                                    () => _courseStatusFilter = 'ACTIVE',
                                  ),
                                ),
                                const SizedBox(width: 6),
                                ChoiceChip(
                                  label: const Text(
                                    'Archived',
                                    style: TextStyle(fontSize: 11),
                                  ),
                                  selected: _courseStatusFilter == 'ARCHIVED',
                                  onSelected: (_) => setState(
                                    () => _courseStatusFilter = 'ARCHIVED',
                                  ),
                                ),
                                if (_courseLevelFilter != 'ALL' ||
                                    _courseStatusFilter != 'ALL' ||
                                    _courseSearchCtrl.text.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  TextButton(
                                    onPressed: () {
                                      _courseSearchCtrl.clear();
                                      setState(() {
                                        _courseLevelFilter = 'ALL';
                                        _courseStatusFilter = 'ALL';
                                      });
                                    },
                                    child: const Text('Clear'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: filteredCourses.isEmpty
                          ? Center(
                              child: Text(
                                'Koorsiin hin argamne.',
                                style: TextStyle(
                                  color: AppColors.textSecondary(context),
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                              itemCount: filteredCourses.length,
                              itemBuilder: (context, index) {
                                final c = filteredCourses[index];
                                final sameLevelCourses = filteredCourses
                                    .where(
                                      (item) =>
                                          item.academicLevelId ==
                                          c.academicLevelId,
                                    )
                                    .toList();
                                final posInLevel = sameLevelCourses.indexWhere(
                                  (item) => item.id == c.id,
                                );

                                return Card(
                                  color: AppColors.cardBg(context),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: AppColors.border(context),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: accent.withOpacity(0.14),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '#${c.displayOrder}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: accent,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                c.title,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14,
                                                  color: AppColors.textPrimary(
                                                    context,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${_levelNameFor(coursesProv, c.academicLevelId)} • ${c.academicYear} • ${c.lessons.length} ${loc.translate('lessons')}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color:
                                                      AppColors.textSecondary(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 2,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: c.isActive
                                                      ? AppColors.cyberEmerald
                                                            .withOpacity(0.15)
                                                      : Colors.grey.withOpacity(
                                                          0.2,
                                                        ),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Text(
                                                  c.isActive
                                                      ? loc.translate(
                                                          'published',
                                                        )
                                                      : 'Archived',
                                                  style: TextStyle(
                                                    color: c.isActive
                                                        ? AppColors.cyberEmerald
                                                        : AppColors
                                                              .textSecondary(
                                                                context,
                                                              ),
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.arrow_upward_rounded,
                                                size: 18,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: posInLevel <= 0
                                                  ? null
                                                  : () async {
                                                      final reordered =
                                                          List<CourseModel>.from(
                                                            sameLevelCourses,
                                                          );
                                                      final moved = reordered
                                                          .removeAt(posInLevel);
                                                      reordered.insert(
                                                        posInLevel - 1,
                                                        moved,
                                                      );
                                                      await coursesProv
                                                          .adminReorderCoursesInLevel(
                                                            c.academicLevelId,
                                                            reordered,
                                                          );
                                                    },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.arrow_downward_rounded,
                                                size: 18,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed:
                                                  posInLevel < 0 ||
                                                      posInLevel >=
                                                          sameLevelCourses
                                                                  .length -
                                                              1
                                                  ? null
                                                  : () async {
                                                      final reordered =
                                                          List<CourseModel>.from(
                                                            sameLevelCourses,
                                                          );
                                                      final moved = reordered
                                                          .removeAt(posInLevel);
                                                      reordered.insert(
                                                        posInLevel + 1,
                                                        moved,
                                                      );
                                                      await coursesProv
                                                          .adminReorderCoursesInLevel(
                                                            c.academicLevelId,
                                                            reordered,
                                                          );
                                                    },
                                            ),
                                          ],
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) async {
                                            if (action == 'edit') {
                                              await _showCourseFormModal(
                                                context,
                                                loc,
                                                existing: c,
                                              );
                                            } else if (action == 'preview') {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      MonthlyCurriculumScreen(
                                                        course: c,
                                                      ),
                                                ),
                                              );
                                            } else if (action == 'move') {
                                              await _showMoveCourseLevelDialog(
                                                context,
                                                c,
                                                coursesProv,
                                              );
                                            } else if (action == 'toggle') {
                                              await coursesProv
                                                  .adminSetCourseActive(
                                                    c.id,
                                                    !c.isActive,
                                                  );
                                            } else if (action == 'delete') {
                                              await _confirmDeleteCourse(
                                                context,
                                                c,
                                                coursesProv,
                                              );
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Edit Course'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'preview',
                                              child: Text('Preview as Student'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'move',
                                              child: Text('Move Level'),
                                            ),
                                            PopupMenuItem(
                                              value: 'toggle',
                                              child: Text(
                                                c.isActive
                                                    ? 'Archive / Deactivate'
                                                    : 'Restore / Activate',
                                              ),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Color(0xFFDC2626),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),

                // TAB 2: LESSONS
                Column(
                  children: [
                    Container(
                      color: AppColors.cardBg(context),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          TextField(
                            controller: _lessonSearchCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: 'Search lessons...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: _lessonSearchCtrl.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear_rounded),
                                      onPressed: () {
                                        _lessonSearchCtrl.clear();
                                        setState(() {});
                                      },
                                    )
                                  : null,
                              contentPadding: EdgeInsets.zero,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                PopupMenuButton<String>(
                                  onSelected: (v) =>
                                      setState(() => _lessonCourseFilter = v),
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'ALL',
                                      child: Text('All Courses'),
                                    ),
                                    ...coursesProv.courses.map(
                                      (c) => PopupMenuItem(
                                        value: c.id,
                                        child: Text(
                                          c.title,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ),
                                  ],
                                  child: Chip(
                                    label: Text(
                                      _lessonCourseFilter == 'ALL'
                                          ? 'Course: All'
                                          : coursesProv.courses
                                                .firstWhere(
                                                  (c) =>
                                                      c.id ==
                                                      _lessonCourseFilter,
                                                  orElse: () => coursesProv
                                                      .courses
                                                      .first,
                                                )
                                                .title,
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                PopupMenuButton<PublicationStatus?>(
                                  onSelected: (v) =>
                                      setState(() => _lessonStatusFilter = v),
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: null,
                                      child: Text('Status: All'),
                                    ),
                                    ...PublicationStatus.values.map(
                                      (s) => PopupMenuItem(
                                        value: s,
                                        child: Text(s.name.toUpperCase()),
                                      ),
                                    ),
                                  ],
                                  child: Chip(
                                    label: Text(
                                      _lessonStatusFilter == null
                                          ? 'Status: All'
                                          : _lessonStatusFilter!.name
                                                .toUpperCase(),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                PopupMenuButton<LessonAccessLevel?>(
                                  onSelected: (v) =>
                                      setState(() => _lessonAccessFilter = v),
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: null,
                                      child: Text('Access: All'),
                                    ),
                                    ...LessonAccessLevel.values.map(
                                      (a) => PopupMenuItem(
                                        value: a,
                                        child: Text(_accessLevelLabel(a)),
                                      ),
                                    ),
                                  ],
                                  child: Chip(
                                    label: Text(
                                      _lessonAccessFilter == null
                                          ? 'Access: All'
                                          : _accessLevelLabel(
                                              _lessonAccessFilter!,
                                            ),
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ),
                                ),
                                if (_lessonCourseFilter != 'ALL' ||
                                    _lessonStatusFilter != null ||
                                    _lessonAccessFilter != null ||
                                    _lessonSearchCtrl.text.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  TextButton(
                                    onPressed: () {
                                      _lessonSearchCtrl.clear();
                                      setState(() {
                                        _lessonCourseFilter = 'ALL';
                                        _lessonStatusFilter = null;
                                        _lessonAccessFilter = null;
                                      });
                                    },
                                    child: const Text('Clear'),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (_isBulkSelectMode) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  '${_selectedLessonIds.length} selected',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: accent,
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      if (_selectedLessonIds.length ==
                                          allLessonsWithCourse.length) {
                                        _selectedLessonIds.clear();
                                      } else {
                                        _selectedLessonIds.addAll(
                                          allLessonsWithCourse.map(
                                            (e) => e.lesson.id,
                                          ),
                                        );
                                      }
                                    });
                                  },
                                  child: const Text('Select All'),
                                ),
                                TextButton(
                                  onPressed: _selectedLessonIds.isEmpty
                                      ? null
                                      : () async {
                                          await coursesProv
                                              .adminBulkUpdateLessonStatus(
                                                _selectedLessonIds.toList(),
                                                PublicationStatus.published,
                                              );
                                          if (mounted) {
                                            setState(() {
                                              _selectedLessonIds.clear();
                                              _isBulkSelectMode = false;
                                            });
                                          }
                                        },
                                  child: const Text('Publish'),
                                ),
                                TextButton(
                                  onPressed: _selectedLessonIds.isEmpty
                                      ? null
                                      : () async {
                                          await coursesProv
                                              .adminBulkUpdateLessonStatus(
                                                _selectedLessonIds.toList(),
                                                PublicationStatus.archived,
                                              );
                                          if (mounted) {
                                            setState(() {
                                              _selectedLessonIds.clear();
                                              _isBulkSelectMode = false;
                                            });
                                          }
                                        },
                                  child: const Text('Archive'),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(
                      child: allLessonsWithCourse.isEmpty
                          ? Center(
                              child: Text(
                                'Darsiin hin argamne.',
                                style: TextStyle(
                                  color: AppColors.textSecondary(context),
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                              itemCount: allLessonsWithCourse.length,
                              itemBuilder: (context, index) {
                                final item = allLessonsWithCourse[index];
                                final l = item.lesson;
                                final parentCourse = item.course;
                                final sameMonthLessons = parentCourse.lessons
                                    .where(
                                      (x) => x.monthNumber == l.monthNumber,
                                    )
                                    .toList()
                                  ..sort(
                                    (a, b) => a.lessonNumber.compareTo(
                                      b.lessonNumber,
                                    ),
                                  );
                                final posInMonth = sameMonthLessons.indexWhere(
                                  (x) => x.id == l.id,
                                );

                                return Card(
                                  color: AppColors.cardBg(context),
                                  margin: const EdgeInsets.only(bottom: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    side: BorderSide(
                                      color: AppColors.border(context),
                                    ),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        if (_isBulkSelectMode)
                                          Checkbox(
                                            value: _selectedLessonIds.contains(
                                              l.id,
                                            ),
                                            onChanged: (v) {
                                              setState(() {
                                                if (v == true) {
                                                  _selectedLessonIds.add(l.id);
                                                } else {
                                                  _selectedLessonIds.remove(
                                                    l.id,
                                                  );
                                                }
                                              });
                                            },
                                          ),
                                        Container(
                                          width: 36,
                                          height: 36,
                                          decoration: BoxDecoration(
                                            color: accent.withOpacity(0.14),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              '#${l.lessonNumber}',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: accent,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l.title,
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13.5,
                                                  color: AppColors.textPrimary(
                                                    context,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '${parentCourse.title} • Ji\'a ${l.monthNumber} • ${l.contentType.name.toUpperCase()} • ${l.duration}',
                                                style: TextStyle(
                                                  fontSize: 11.5,
                                                  color:
                                                      AppColors.textSecondary(
                                                        context,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 4,
                                                children: [
                                                  _StatusBadge(
                                                    label: l
                                                        .publicationStatus
                                                        .name
                                                        .toUpperCase(),
                                                    color:
                                                        l.publicationStatus ==
                                                            PublicationStatus
                                                                .published
                                                        ? AppColors.cyberEmerald
                                                        : Colors.amber,
                                                  ),
                                                  _StatusBadge(
                                                    label: l.accessLevel ==
                                                            LessonAccessLevel
                                                                .publicFree
                                                        ? 'FREE'
                                                        : l.accessLevel ==
                                                              LessonAccessLevel
                                                                  .authenticatedFree
                                                        ? 'SIGNED-IN'
                                                        : 'PAID',
                                                    color: accent,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(
                                                Icons.arrow_upward_rounded,
                                                size: 18,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed: posInMonth <= 0
                                                  ? null
                                                  : () async {
                                                      final reordered =
                                                          List<LessonModel>.from(
                                                            sameMonthLessons,
                                                          );
                                                      final moved = reordered
                                                          .removeAt(posInMonth);
                                                      reordered.insert(
                                                        posInMonth - 1,
                                                        moved,
                                                      );
                                                      await coursesProv
                                                          .adminReorderLessonsInCourse(
                                                            courseId:
                                                                parentCourse.id,
                                                            monthNumber:
                                                                l.monthNumber,
                                                            orderedLessons:
                                                                reordered,
                                                          );
                                                    },
                                            ),
                                            IconButton(
                                              icon: const Icon(
                                                Icons.arrow_downward_rounded,
                                                size: 18,
                                              ),
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onPressed:
                                                  posInMonth < 0 ||
                                                      posInMonth >=
                                                          sameMonthLessons
                                                                  .length -
                                                              1
                                                  ? null
                                                  : () async {
                                                      final reordered =
                                                          List<LessonModel>.from(
                                                            sameMonthLessons,
                                                          );
                                                      final moved = reordered
                                                          .removeAt(posInMonth);
                                                      reordered.insert(
                                                        posInMonth + 1,
                                                        moved,
                                                      );
                                                      await coursesProv
                                                          .adminReorderLessonsInCourse(
                                                            courseId:
                                                                parentCourse.id,
                                                            monthNumber:
                                                                l.monthNumber,
                                                            orderedLessons:
                                                                reordered,
                                                          );
                                                    },
                                            ),
                                          ],
                                        ),
                                        PopupMenuButton<String>(
                                          onSelected: (action) async {
                                            if (action == 'edit') {
                                              _showLessonFormModal(
                                                context,
                                                loc,
                                                existing: l,
                                              );
                                            } else if (action == 'preview') {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      LessonDetailsScreen(
                                                        courseId:
                                                            parentCourse.id,
                                                        courseTitle:
                                                            parentCourse.title,
                                                        instructor: parentCourse
                                                            .instructor,
                                                        lesson: l,
                                                      ),
                                                ),
                                              );
                                            } else if (action == 'publish') {
                                              await coursesProv
                                                  .adminToggleLessonStatus(
                                                    l.id,
                                                    l.publicationStatus ==
                                                            PublicationStatus
                                                                .published
                                                        ? PublicationStatus
                                                              .archived
                                                        : PublicationStatus
                                                              .published,
                                                  );
                                            } else if (action == 'delete') {
                                              await _confirmDeleteLesson(
                                                context,
                                                l,
                                                coursesProv,
                                              );
                                            }
                                          },
                                          itemBuilder: (_) => [
                                            const PopupMenuItem(
                                              value: 'edit',
                                              child: Text('Edit / Move Lesson'),
                                            ),
                                            const PopupMenuItem(
                                              value: 'preview',
                                              child: Text('Preview as Student'),
                                            ),
                                            PopupMenuItem(
                                              value: 'publish',
                                              child: Text(
                                                l.publicationStatus ==
                                                        PublicationStatus
                                                            .published
                                                    ? 'Archive / Unpublish'
                                                    : 'Publish',
                                              ),
                                            ),
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Color(0xFFDC2626),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _LessonWithCourse {
  final LessonModel lesson;
  final CourseModel course;
  const _LessonWithCourse({required this.lesson, required this.course});
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
