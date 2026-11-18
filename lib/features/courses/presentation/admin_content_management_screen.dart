import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/models/course_model.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/lesson_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/services/location_service.dart';
import '../providers/courses_provider.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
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
    super.dispose();
  }

  Future<void> _showAddCourseModal(
    BuildContext context,
    AppLocalizations loc,
  ) async {
    final coursesProv = context.read<CoursesProvider>();
    List<AcademicYearModel> academicYears = [];
    try {
      academicYears = await LocationService().getActiveAcademicYears();
    } catch (_) {
      // Keep the legacy label-only course path available if the optional
      // academic-years table is not available in an older environment.
    }
    if (!context.mounted) return;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final academicYearCtrl = TextEditingController(text: '2026/2027');
    final instructorCtrl = TextEditingController(
      text: 'Sheikh Dawid Mohammed Shune',
    );
    String selectedLevelId = coursesProv.academicLevels.isNotEmpty
        ? coursesProv.academicLevels.first.id
        : 'al_01';
    AcademicYearModel? selectedAcademicYear = academicYears.isNotEmpty
        ? academicYears.first
        : null;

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
                          loc.translate('addCourse'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D3823),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Mata duree Koorsii (Title)',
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
                          value: selectedLevelId,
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
                              labelText: 'Bara barnootaa (e.g. 2026/2027)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        if (academicYears.isEmpty) const SizedBox(height: 10),
                        TextField(
                          controller: descCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Ibsa Koorsii (Description)',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D3823),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () async {
                            final academicYear =
                                selectedAcademicYear?.name ??
                                academicYearCtrl.text.trim();
                            if (titleCtrl.text.trim().isEmpty ||
                                academicYear.isEmpty) {
                              return;
                            }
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
                            );
                            await coursesProv.adminAddCourse(newCourse);
                            if (modalCtx.mounted) {
                              Navigator.of(modalCtx).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    loc.translate('courseAddedSuccess'),
                                  ),
                                ),
                              );
                            }
                          },
                          child: Text(loc.translate('submit')),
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

  void _showAddLessonModal(BuildContext context, AppLocalizations loc) {
    final coursesProv = context.read<CoursesProvider>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final contentTextCtrl = TextEditingController();
    final durationCtrl = TextEditingController(text: '30:00');

    if (coursesProv.courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dursa koorsiin jiraachuu qaba.')),
      );
      return;
    }

    String selectedCourseId = coursesProv.courses.first.id;
    int selectedMonth = 1;
    LessonContentType selectedType = LessonContentType.audio;
    LessonAccessLevel selectedAccessLevel =
        LessonAccessLevel.subscriptionRequired;
    PlatformFile? selectedFile;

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
                          loc.translate('addLesson'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D3823),
                          ),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          value: selectedCourseId,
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
                                    setModalState(() => selectedType = val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<LessonAccessLevel>(
                          value: selectedAccessLevel,
                          decoration: const InputDecoration(
                            labelText: 'Access policy (authoritative)',
                            border: OutlineInputBorder(),
                          ),
                          items: LessonAccessLevel.values.map((level) {
                            return DropdownMenuItem(
                              value: level,
                              child: Text(_accessLevelLabel(level)),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setModalState(() => selectedAccessLevel = value);
                            }
                          },
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: titleCtrl,
                          decoration: InputDecoration(
                            labelText: loc.translate('lessonTitle'),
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
                        if (selectedType != LessonContentType.text &&
                            selectedType != LessonContentType.externalLink) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.attach_file_rounded),
                            label: Text(
                              selectedFile == null
                                  ? 'Faayila PDF/audio/video filadhu'
                                  : selectedFile!.name,
                            ),
                            onPressed: () async {
                              final result = await FilePicker.platform
                                  .pickFiles(
                                    withData: true,
                                    type: FileType.custom,
                                    allowedExtensions:
                                        selectedType == LessonContentType.pdf
                                        ? ['pdf']
                                        : selectedType ==
                                              LessonContentType.audio
                                        ? ['mp3', 'm4a', 'wav', 'aac']
                                        : ['mp4', 'mov', 'mkv'],
                                  );
                              if (result != null &&
                                  result.files.single.bytes != null) {
                                setModalState(
                                  () => selectedFile = result.files.single,
                                );
                              }
                            },
                          ),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0D3823),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () async {
                            if (titleCtrl.text.trim().isEmpty) return;

                            final selectedCourse = coursesProv.courses
                                .firstWhere(
                                  (course) => course.id == selectedCourseId,
                                );
                            final nextLessonNumber =
                                selectedCourse.lessons
                                    .where(
                                      (lesson) =>
                                          lesson.monthNumber == selectedMonth,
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
                              duration: durationCtrl.text.trim(),
                              publicationStatus: PublicationStatus.published,
                              accessLevel: selectedAccessLevel,
                              publishedAt: DateTime.now(),
                            );

                            final insertedLessonId = await coursesProv
                                .adminCreateLesson(newLesson);
                            if (insertedLessonId == null) {
                              if (modalCtx.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      loc.translate('lessonAddFailed'),
                                    ),
                                  ),
                                );
                              }
                              return;
                            }
                            if (selectedFile?.bytes != null) {
                              final uploaded = await coursesProv
                                  .adminUploadLessonFile(
                                    lessonId: insertedLessonId,
                                    fileName: selectedFile!.name,
                                    bytes: selectedFile!.bytes!,
                                    contentType:
                                        selectedFile!.extension == 'pdf'
                                        ? 'application/pdf'
                                        : selectedFile!.extension == 'mp4' ||
                                              selectedFile!.extension ==
                                                  'mov' ||
                                              selectedFile!.extension == 'mkv'
                                        ? 'video/*'
                                        : 'audio/*',
                                  );
                              if (!uploaded) {
                                if (modalCtx.mounted) {
                                  Navigator.of(modalCtx).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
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
                          child: Text(loc.translate('saveLesson')),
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

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final coursesProv = context.watch<CoursesProvider>();

    // Strict role protection check
    if (authProv.currentUser?.role != UserRole.admin) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D3823),
          title: Text(loc.translate('adminContentMgmt')),
        ),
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
                    color: Color(0xFF991B1B),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D3823),
        title: Text(loc.translate('adminContentMgmt')),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFC5A059),
          tabs: [
            Tab(text: loc.translate('courses')),
            Tab(text: loc.translate('lessons')),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0D3823),
        foregroundColor: const Color(0xFFC5A059),
        icon: const Icon(Icons.add_rounded),
        label: Text(
          _tabController.index == 0
              ? loc.translate('addCourse')
              : loc.translate('addLesson'),
        ),
        onPressed: () {
          if (_tabController.index == 0) {
            _showAddCourseModal(context, loc);
          } else {
            _showAddLessonModal(context, loc);
          }
        },
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Courses
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: coursesProv.courses.length,
            itemBuilder: (context, index) {
              final c = coursesProv.courses[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.menu_book_rounded,
                    color: Color(0xFF0D3823),
                  ),
                  title: Text(
                    c.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${c.instructor} • ${c.academicYear} • ${c.lessons.length} ${loc.translate('lessons')}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF8EF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      loc.translate('published'),
                      style: const TextStyle(
                        color: Color(0xFF27AE60),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),

          // Tab 2: Lessons
          ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: coursesProv.courses
                .expand((c) => c.lessons)
                .toList()
                .length,
            itemBuilder: (context, index) {
              final allLessons = coursesProv.courses
                  .expand((c) => c.lessons)
                  .toList();
              final l = allLessons[index];
              final parentCourse = coursesProv.courses.firstWhere(
                (course) => course.id == l.courseId,
              );

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.play_circle_fill_rounded,
                    color: Color(0xFF0D3823),
                  ),
                  title: Text(
                    l.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  subtitle: Text(
                    '${parentCourse.academicYear} • Ji\'a ${l.monthNumber} • ${l.duration} • ${l.contentType.name.toUpperCase()}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  trailing: IconButton(
                    icon: Icon(
                      l.publicationStatus == PublicationStatus.published
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      color: l.publicationStatus == PublicationStatus.published
                          ? const Color(0xFF27AE60)
                          : Colors.grey,
                    ),
                    onPressed: () {
                      final next =
                          l.publicationStatus == PublicationStatus.published
                          ? PublicationStatus.archived
                          : PublicationStatus.published;
                      coursesProv.adminToggleLessonStatus(l.id, next);
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
