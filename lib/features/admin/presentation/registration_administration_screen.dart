import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/kebele_model.dart';
import '../../../core/models/student_profile_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/village_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/registration_admin_service.dart';

class RegistrationAdministrationScreen extends StatefulWidget {
  const RegistrationAdministrationScreen({super.key});

  @override
  State<RegistrationAdministrationScreen> createState() =>
      _RegistrationAdministrationScreenState();
}

class _RegistrationAdministrationScreenState
    extends State<RegistrationAdministrationScreen> {
  final _service = RegistrationAdminService();
  final _studentSearchController = TextEditingController();
  late Future<_RegistrationAdminData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _dataFuture = _load();
    });
  }

  @override
  void dispose() {
    _studentSearchController.dispose();
    super.dispose();
  }

  void _searchStudents(String value) {
    setState(() {
      _dataFuture = _load(query: value);
    });
  }

  Future<_RegistrationAdminData> _load({String query = ''}) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
      return const _RegistrationAdminData(
        kebeles: <KebeleModel>[],
        villages: <VillageModel>[],
        years: <AcademicYearModel>[],
        students: <StudentProfileModel>[],
      );
    }
    final results = await Future.wait([
      _service.fetchKebeles(),
      _service.fetchVillages(),
      _service.fetchAcademicYears(),
      _service.fetchStudents(query: query),
    ]);
    return _RegistrationAdminData(
      kebeles: results[0] as List<KebeleModel>,
      villages: results[1] as List<VillageModel>,
      years: results[2] as List<AcademicYearModel>,
      students: results[3] as List<StudentProfileModel>,
    );
  }

  Future<void> _showError(Object error) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Operation failed: $error')));
  }

  Future<void> _editKebele([KebeleModel? item]) async {
    final result = await _textDialog(
      title: item == null ? 'Add Kebele' : 'Edit Kebele',
      initial: item?.name ?? '',
      label: 'Kebele name',
    );
    if (result == null || result.trim().isEmpty) return;
    try {
      await _service.saveKebele(
        id: item?.id,
        name: result,
        isActive: item?.isActive ?? true,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _editVillage(
    List<KebeleModel> kebeles, [
    VillageModel? item,
  ]) async {
    if (kebeles.isEmpty) return;
    final nameController = TextEditingController(text: item?.name ?? '');
    String selectedKebele = item?.kebeleId ?? kebeles.first.id;
    final result = await showDialog<_VillageFormResult>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(item == null ? 'Add Village' : 'Edit Village'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Village name'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: selectedKebele,
                decoration: const InputDecoration(labelText: 'Parent Kebele'),
                items: kebeles
                    .map(
                      (k) => DropdownMenuItem(value: k.id, child: Text(k.name)),
                    )
                    .toList(),
                onChanged: (value) =>
                    setDialogState(() => selectedKebele = value!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                _VillageFormResult(nameController.text, selectedKebele),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    if (result == null || result.name.trim().isEmpty) return;
    try {
      await _service.saveVillage(
        id: item?.id,
        kebeleId: result.kebeleId,
        name: result.name,
        isActive: item?.isActive ?? true,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _editYear([AcademicYearModel? item]) async {
    final nameController = TextEditingController(text: item?.name ?? '');
    DateTime start = item?.startDate ?? DateTime.now();
    DateTime end =
        item?.endDate ?? DateTime(start.year + 1, start.month, start.day);
    final result = await showDialog<_YearFormResult>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            item == null ? 'Add Academic Year' : 'Edit Academic Year',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Name / label'),
              ),
              ListTile(
                title: Text('Start: ${_dateLabel(start)}'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDate: start,
                  );
                  if (picked != null) setDialogState(() => start = picked);
                },
              ),
              ListTile(
                title: Text('End: ${_dateLabel(end)}'),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDate: end,
                  );
                  if (picked != null) setDialogState(() => end = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                context,
                _YearFormResult(nameController.text, start, end),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    if (result == null || result.name.trim().isEmpty) return;
    try {
      await _service.saveAcademicYear(
        id: item?.id,
        name: result.name,
        startDate: result.start,
        endDate: result.end,
        isActive: item?.isActive ?? true,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<String?> _textDialog({
    required String title,
    required String initial,
    required String label,
  }) async {
    final controller = TextEditingController(text: initial);
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    return value;
  }

  String _dateLabel(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Registration Administration'),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Administrator permission required to access this screen.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registration Administration'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: _reload, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: FutureBuilder<_RegistrationAdminData>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Unable to load administration data: ${snapshot.error}',
              ),
            );
          }
          final data = snapshot.data!;
          return DefaultTabController(
            length: 4,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Kebeles'),
                    Tab(text: 'Villages'),
                    Tab(text: 'Academic years'),
                    Tab(text: 'Students'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _listTab<KebeleModel>(
                        data.kebeles,
                        'No kebeles',
                        (item) => _editKebele(item),
                        (item) =>
                            '${item.name} • ${item.isActive ? 'Active' : 'Inactive'}',
                      ),
                      _listTab<VillageModel>(
                        data.villages,
                        'No villages',
                        (item) => _editVillage(data.kebeles, item),
                        (item) =>
                            '${item.name} • ${data.kebeles.firstWhere(
                              (k) => k.id == item.kebeleId,
                              orElse: () => const KebeleModel(id: '', name: 'Unknown'),
                            ).name}',
                      ),
                      _listTab<AcademicYearModel>(
                        data.years,
                        'No academic years',
                        (item) => _editYear(item),
                        (item) =>
                            '${item.name} • ${item.isActive ? 'Active' : 'Inactive'}',
                      ),
                      ListView.builder(
                        itemCount: data.students.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: TextField(
                                controller: _studentSearchController,
                                decoration: const InputDecoration(
                                  labelText: 'Search student name or phone',
                                  prefixIcon: Icon(Icons.search),
                                  border: OutlineInputBorder(),
                                ),
                                onSubmitted: _searchStudents,
                              ),
                            );
                          }
                          final student = data.students[index - 1];
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(
                                student.fullName.isEmpty
                                    ? '?'
                                    : student.fullName[0].toUpperCase(),
                              ),
                            ),
                            title: Text(student.fullName),
                            subtitle: Text(
                              '${student.phoneNumber} • ${student.academicYearName ?? 'Year not set'} • ${student.accountStatus}',
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (status) =>
                                  _changeStudentStatus(student, status),
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'active',
                                  child: Text('Activate'),
                                ),
                                PopupMenuItem(
                                  value: 'suspended',
                                  child: Text('Suspend'),
                                ),
                                PopupMenuItem(
                                  value: 'deactivated',
                                  child: Text('Deactivate'),
                                ),
                              ],
                            ),
                            onTap: () => _showStudentDetails(student),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _changeStudentStatus(
    StudentProfileModel student,
    String status,
  ) async {
    try {
      final adminId = context.read<AuthProvider>().currentUser?.id;
      if (adminId == null || adminId.isEmpty) {
        throw StateError('Authenticated administrator is required.');
      }
      await _service.updateStudentAccountStatus(
        studentId: student.id,
        status: status,
        adminId: adminId,
        reason: 'Changed from administrator console',
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  void _showStudentDetails(StudentProfileModel student) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(student.fullName),
        content: Text(
          'Phone: ${student.phoneNumber}\n'
          'Academic level: ${student.academicLevelName ?? '-'}\n'
          'Academic year: ${student.academicYearName ?? '-'}\n'
          'Kebele: ${student.kebeleName ?? '-'}\n'
          'Village: ${student.villageName ?? '-'}\n'
          'Account: ${student.accountStatus}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _listTab<T>(
    List<T> items,
    String empty,
    Future<void> Function(T?) onEdit,
    String Function(T) label,
  ) {
    return Column(
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
              onPressed: () => onEdit(null),
              icon: const Icon(Icons.add),
              label: const Text('Add'),
            ),
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Text(empty))
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) => ListTile(
                    title: Text(label(items[index])),
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => onEdit(items[index]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _RegistrationAdminData {
  final List<KebeleModel> kebeles;
  final List<VillageModel> villages;
  final List<AcademicYearModel> years;
  final List<StudentProfileModel> students;
  const _RegistrationAdminData({
    required this.kebeles,
    required this.villages,
    required this.years,
    required this.students,
  });
}

class _VillageFormResult {
  final String name;
  final String kebeleId;
  const _VillageFormResult(this.name, this.kebeleId);
}

class _YearFormResult {
  final String name;
  final DateTime start;
  final DateTime end;
  const _YearFormResult(this.name, this.start, this.end);
}
