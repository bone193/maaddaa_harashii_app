import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/models/academic_level_model.dart';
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
  final Set<String> _selectedStudentIds = {};
  String? _filterGender;
  String? _filterLevelId;
  String? _filterYearId;
  String? _filterKebeleId;
  String? _filterVillageId;
  String? _filterAccountStatus;
  late Future<_RegistrationAdminData> _dataFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Widget _buildStudentsTab(_RegistrationAdminData data) {
    final students = data.students.where((student) {
      return (_filterGender == null || student.gender == _filterGender) &&
          (_filterLevelId == null ||
              student.academicLevelId == _filterLevelId) &&
          (_filterYearId == null || student.academicYearId == _filterYearId) &&
          (_filterKebeleId == null || student.kebeleId == _filterKebeleId) &&
          (_filterVillageId == null || student.villageId == _filterVillageId) &&
          (_filterAccountStatus == null ||
              student.accountStatus.toLowerCase() == _filterAccountStatus);
    }).toList();
    final allVisibleSelected =
        students.isNotEmpty &&
        students.every((s) => _selectedStudentIds.contains(s.id));
    final activeCount = students
        .where((student) => student.accountStatus.toLowerCase() == 'active')
        .length;
    final pendingCount = students
        .where((student) => student.accountStatus.toLowerCase() == 'pending')
        .length;
    final suspendedCount = students
        .where((student) => student.accountStatus.toLowerCase() == 'suspended')
        .length;
    final deactivatedCount = students
        .where(
          (student) => student.accountStatus.toLowerCase() == 'deactivated',
        )
        .length;
    final maleCount = students
        .where((student) => student.gender?.toLowerCase() == 'male')
        .length;
    final femaleCount = students
        .where((student) => student.gender?.toLowerCase() == 'female')
        .length;
    final unsetGenderCount = students
        .where((student) => student.gender == null || student.gender!.isEmpty)
        .length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              TextField(
                controller: _studentSearchController,
                decoration: const InputDecoration(
                  labelText: 'Search name or phone',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onSubmitted: _searchStudents,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                children: [
                  _filterDropdown(
                    label: 'Gender',
                    value: _filterGender,
                    options: const {'male': 'Male', 'female': 'Female'},
                    onChanged: (value) => setState(() => _filterGender = value),
                  ),
                  _filterDropdown(
                    label: 'Academic level',
                    value: _filterLevelId,
                    options: {
                      for (final item in data.levels) item.id: item.name,
                    },
                    onChanged: (value) =>
                        setState(() => _filterLevelId = value),
                  ),
                  _filterDropdown(
                    label: 'Academic year',
                    value: _filterYearId,
                    options: {
                      for (final item in data.years) item.id: item.name,
                    },
                    onChanged: (value) => setState(() => _filterYearId = value),
                  ),
                  _filterDropdown(
                    label: 'Kebele',
                    value: _filterKebeleId,
                    options: {
                      for (final item in data.kebeles) item.id: item.name,
                    },
                    onChanged: (value) => setState(() {
                      _filterKebeleId = value;
                      _filterVillageId = null;
                    }),
                  ),
                  _filterDropdown(
                    label: 'Village',
                    value: _filterVillageId,
                    options: {
                      for (final item in data.villages.where(
                        (village) =>
                            _filterKebeleId == null ||
                            village.kebeleId == _filterKebeleId,
                      ))
                        item.id: item.name,
                    },
                    onChanged: (value) =>
                        setState(() => _filterVillageId = value),
                  ),
                  _filterDropdown(
                    label: 'Account status',
                    value: _filterAccountStatus,
                    options: const {
                      'active': 'Active',
                      'pending': 'Pending',
                      'suspended': 'Suspended',
                      'deactivated': 'Deactivated',
                    },
                    onChanged: (value) =>
                        setState(() => _filterAccountStatus = value),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 72,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _studentSummaryCard('Matched', students.length),
                    _studentSummaryCard('Male', maleCount),
                    _studentSummaryCard('Female', femaleCount),
                    _studentSummaryCard('Gender unset', unsetGenderCount),
                    _studentSummaryCard('Active', activeCount),
                    _studentSummaryCard('Pending', pendingCount),
                    _studentSummaryCard('Suspended', suspendedCount),
                    _studentSummaryCard('Deactivated', deactivatedCount),
                  ],
                ),
              ),
              Row(
                children: [
                  Checkbox(
                    value: allVisibleSelected,
                    onChanged: (checked) => setState(() {
                      if (checked == true) {
                        _selectedStudentIds.addAll(students.map((s) => s.id));
                      } else {
                        _selectedStudentIds.removeAll(
                          students.map((s) => s.id),
                        );
                      }
                    }),
                  ),
                  Expanded(
                    child: Text(
                      '${_selectedStudentIds.length} selected',
                    ),
                  ),
                  if (_selectedStudentIds.isNotEmpty)
                    PopupMenuButton<String>(
                      tooltip: 'Apply action to selected students',
                      icon: const Icon(Icons.manage_accounts_outlined),
                      onSelected: _bulkUpdateStudentStatus,
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'active',
                          child: Text('Activate selected'),
                        ),
                        PopupMenuItem(
                          value: 'suspended',
                          child: Text('Suspend selected'),
                        ),
                        PopupMenuItem(
                          value: 'deactivated',
                          child: Text('Deactivate selected'),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: students.isEmpty
              ? const Center(child: Text('No students match these filters.'))
              : ListView.separated(
                  itemCount: students.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return ListTile(
                      leading: Checkbox(
                        value: _selectedStudentIds.contains(student.id),
                        onChanged: (selected) => setState(() {
                          if (selected == true) {
                            _selectedStudentIds.add(student.id);
                          } else {
                            _selectedStudentIds.remove(student.id);
                          }
                        }),
                      ),
                      title: Text(student.fullName),
                      subtitle: Text(
                        '${student.gender ?? 'Gender not set'} • '
                        '${student.academicLevelName ?? 'Level not set'} • '
                        '${student.academicYearName ?? 'Year not set'}\n'
                        '${student.kebeleName ?? 'Kebele not set'} / '
                        '${student.villageName ?? 'Village not set'} • '
                        '${student.accountStatus}',
                      ),
                      isThreeLine: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (action) {
                          if (action == 'details') {
                            _showStudentDetails(student, data);
                          } else {
                            _changeStudentStatus(student, action);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'details',
                            child: Text('View / edit details'),
                          ),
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
                      onTap: () => _showStudentDetails(student, data),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _studentSummaryCard(String label, int count) {
    return Card(
      margin: const EdgeInsets.only(right: 8),
      child: SizedBox(
        width: 104,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filterDropdown({
    required String label,
    required String? value,
    required Map<String, String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return SizedBox(
      width: 165,
      child: DropdownButtonFormField<String>(
        value: value ?? '',
        isExpanded: true,
        decoration: InputDecoration(labelText: label, isDense: true),
        items: [
          const DropdownMenuItem(value: '', child: Text('All')),
          ...options.entries.map(
            (entry) => DropdownMenuItem(
              value: entry.key,
              child: Text(entry.value, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
        onChanged: (selected) {
          setState(_selectedStudentIds.clear);
          onChanged(selected == null || selected.isEmpty ? null : selected);
        },
      ),
    );
  }

  Future<void> _bulkUpdateStudentStatus(String status) async {
    final reason = await _textDialog(
      title:
          '${status[0].toUpperCase()}${status.substring(1)} ${_selectedStudentIds.length} selected students',
      initial: '',
      label: 'Reason (required)',
    );
    if (!mounted) return;
    if (reason == null || reason.trim().isEmpty) {
      if (reason != null) _showError(ArgumentError('A reason is required.'));
      return;
    }
    final adminId = context.read<AuthProvider>().currentUser?.id;
    if (adminId == null || adminId.isEmpty) {
      _showError(StateError('Authenticated administrator is required.'));
      return;
    }
    var succeeded = 0;
    var failed = 0;
    for (final studentId in _selectedStudentIds.toList()) {
      try {
        await _service.updateStudentAccountStatus(
          studentId: studentId,
          status: status,
          adminId: adminId,
          reason: reason.trim(),
        );
        succeeded++;
      } catch (_) {
        failed++;
      }
    }
    if (!mounted) return;
    _selectedStudentIds.clear();
    _reload();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Updated $succeeded students; $failed failed.')),
      );
    }
  }

  void _reload() {
    setState(() {
      _selectedStudentIds.clear();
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
      _selectedStudentIds.clear();
      _dataFuture = _load(query: value);
    });
  }

  Future<_RegistrationAdminData> _load({String query = ''}) async {
    final user = context.read<AuthProvider>().currentUser;
    if (user?.role != UserRole.admin && !SupabaseConfig.demoDataEnabled) {
      return const _RegistrationAdminData(
        kebeles: <KebeleModel>[],
        villages: <VillageModel>[],
        levels: <AcademicLevelModel>[],
        years: <AcademicYearModel>[],
        students: <StudentProfileModel>[],
      );
    }
    final results = await Future.wait([
      _service.fetchKebeles(),
      _service.fetchVillages(),
      _service.fetchAcademicLevels(),
      _service.fetchAcademicYears(),
      _service.fetchStudents(query: query),
    ]);
    return _RegistrationAdminData(
      kebeles: results[0] as List<KebeleModel>,
      villages: results[1] as List<VillageModel>,
      levels: results[2] as List<AcademicLevelModel>,
      years: results[3] as List<AcademicYearModel>,
      students: results[4] as List<StudentProfileModel>,
    );
  }

  Future<void> _editAcademicLevel([AcademicLevelModel? item]) async {
    final nameController = TextEditingController(text: item?.name ?? '');
    final codeController = TextEditingController(text: item?.code ?? '');
    final descriptionController = TextEditingController(
      text: item?.description ?? '',
    );
    final orderController = TextEditingController(
      text: (item?.displayOrder ?? 1).toString(),
    );
    final result = await showDialog<_AcademicLevelFormResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          item == null ? 'Add Academic Level' : 'Edit Academic Level',
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Level name'),
              ),
              TextField(
                controller: codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Unique code'),
              ),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              TextField(
                controller: orderController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Display order'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              _AcademicLevelFormResult(
                nameController.text,
                codeController.text,
                descriptionController.text,
                int.tryParse(orderController.text) ?? 1,
              ),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameController.dispose();
    codeController.dispose();
    descriptionController.dispose();
    orderController.dispose();
    if (!mounted || result == null) return;
    try {
      await _service.saveAcademicLevel(
        id: item?.id,
        name: result.name,
        code: result.code,
        description: result.description,
        displayOrder: result.displayOrder,
        isActive: item?.isActive ?? true,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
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

  Future<void> _setLevelActive(AcademicLevelModel item, bool active) async {
    try {
      await _service.saveAcademicLevel(
        id: item.id,
        name: item.name,
        code: item.code,
        description: item.description,
        displayOrder: item.displayOrder,
        isActive: active,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _setKebeleActive(KebeleModel item, bool active) async {
    try {
      await _service.saveKebele(id: item.id, name: item.name, isActive: active);
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _setVillageActive(VillageModel item, bool active) async {
    try {
      await _service.saveVillage(
        id: item.id,
        kebeleId: item.kebeleId,
        name: item.name,
        isActive: active,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _setYearActive(AcademicYearModel item, bool active) async {
    try {
      await _service.saveAcademicYear(
        id: item.id,
        name: item.name,
        startDate: item.startDate,
        endDate: item.endDate,
        isActive: active,
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Future<void> _editStudentAcademicDetails(
    StudentProfileModel student,
    _RegistrationAdminData data,
  ) async {
    String? levelId = student.academicLevelId;
    String? yearId = student.academicYearId;
    String? kebeleId = student.kebeleId;
    String? villageId = student.villageId;
    String? gender = student.gender;
    final result = await showDialog<_StudentAcademicFormResult>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          final matchingVillages = data.villages
              .where(
                (village) =>
                    village.kebeleId == kebeleId &&
                    (village.isActive || village.id == student.villageId),
              )
              .toList();
          if (!matchingVillages.any((village) => village.id == villageId)) {
            villageId = null;
          }
          final selectableLevels = data.levels
              .where(
                (item) => item.isActive || item.id == student.academicLevelId,
              )
              .toList();
          final selectableYears = data.years
              .where(
                (item) => item.isActive || item.id == student.academicYearId,
              )
              .toList();
          final selectableKebeles = data.kebeles
              .where((item) => item.isActive || item.id == student.kebeleId)
              .toList();
          return AlertDialog(
            title: Text('Edit ${student.fullName}'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _choiceField(
                    label: 'Gender',
                    value: gender,
                    choices: const {'male': 'Male', 'female': 'Female'},
                    onChanged: (value) => setDialogState(() => gender = value),
                  ),
                  _choiceField(
                    label: 'Academic level',
                    value: levelId,
                    choices: {
                      for (final item in selectableLevels)
                        item.id: item.isActive
                            ? item.name
                            : '${item.name} (inactive)',
                    },
                    onChanged: (value) => setDialogState(() => levelId = value),
                  ),
                  _choiceField(
                    label: 'Academic year',
                    value: yearId,
                    choices: {
                      for (final item in selectableYears)
                        item.id: item.isActive
                            ? item.name
                            : '${item.name} (inactive)',
                    },
                    onChanged: (value) => setDialogState(() => yearId = value),
                  ),
                  _choiceField(
                    label: 'Kebele',
                    value: kebeleId,
                    choices: {
                      for (final item in selectableKebeles)
                        item.id: item.isActive
                            ? item.name
                            : '${item.name} (inactive)',
                    },
                    onChanged: (value) => setDialogState(() {
                      kebeleId = value;
                      villageId = null;
                    }),
                  ),
                  _choiceField(
                    label: 'Village',
                    value: villageId,
                    choices: {
                      for (final item in matchingVillages)
                        item.id: item.isActive
                            ? item.name
                            : '${item.name} (inactive)',
                    },
                    onChanged: (value) =>
                        setDialogState(() => villageId = value),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed:
                    levelId == null ||
                        yearId == null ||
                        kebeleId == null ||
                        villageId == null ||
                        gender == null
                    ? null
                    : () => Navigator.pop(
                        context,
                        _StudentAcademicFormResult(
                          levelId!,
                          yearId!,
                          kebeleId!,
                          villageId!,
                          gender!,
                        ),
                      ),
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || result == null) return;
    try {
      await _service.updateStudentAcademicDetails(
        studentId: student.id,
        academicLevelId: result.levelId,
        academicYearId: result.yearId,
        kebeleId: result.kebeleId,
        villageId: result.villageId,
        gender: result.gender,
      );
      if (!mounted) return;
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  Widget _choiceField({
    required String label,
    required String? value,
    required Map<String, String> choices,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: choices.containsKey(value) ? value : null,
        decoration: InputDecoration(labelText: label),
        items: choices.entries
            .map(
              (entry) => DropdownMenuItem(
                value: entry.key,
                child: Text(entry.value, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: choices.isEmpty ? null : onChanged,
      ),
    );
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
            length: 5,
            child: Column(
              children: [
                const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Academic levels'),
                    Tab(text: 'Kebeles'),
                    Tab(text: 'Villages'),
                    Tab(text: 'Academic years'),
                    Tab(text: 'Students'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _listTab<AcademicLevelModel>(
                        data.levels,
                        'No academic levels',
                        (item) => _editAcademicLevel(item),
                        (item) =>
                            '${item.name} • ${item.code} • #${item.displayOrder}',
                        isActive: (item) => item.isActive,
                        onToggleActive: _setLevelActive,
                      ),
                      _listTab<KebeleModel>(
                        data.kebeles,
                        'No kebeles',
                        (item) => _editKebele(item),
                        (item) =>
                            '${item.name} • ${item.isActive ? 'Active' : 'Inactive'}',
                        isActive: (item) => item.isActive,
                        onToggleActive: _setKebeleActive,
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
                        isActive: (item) => item.isActive,
                        onToggleActive: _setVillageActive,
                      ),
                      _listTab<AcademicYearModel>(
                        data.years,
                        'No academic years',
                        (item) => _editYear(item),
                        (item) =>
                            '${item.name} • ${item.isActive ? 'Active' : 'Inactive'}',
                        isActive: (item) => item.isActive,
                        onToggleActive: _setYearActive,
                      ),
                      _buildStudentsTab(data),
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
      final reason = await _textDialog(
        title:
            '${status[0].toUpperCase()}${status.substring(1)} ${student.fullName}',
        initial: '',
        label: 'Reason (required)',
      );
      if (!mounted) return;
      if (reason == null || reason.trim().isEmpty) return;
      final adminId = context.read<AuthProvider>().currentUser?.id;
      if (adminId == null || adminId.isEmpty) {
        throw StateError('Authenticated administrator is required.');
      }
      await _service.updateStudentAccountStatus(
        studentId: student.id,
        status: status,
        adminId: adminId,
        reason: reason.trim(),
      );
      _reload();
    } catch (error) {
      _showError(error);
    }
  }

  void _showStudentDetails(
    StudentProfileModel student,
    _RegistrationAdminData data,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(student.fullName),
        content: Text(
          'Phone: ${student.phoneNumber}\n'
          'Gender: ${student.gender ?? 'Not set'}\n'
          'Academic level: ${student.academicLevelName ?? '-'}\n'
          'Academic year: ${student.academicYearName ?? '-'}\n'
          'Kebele: ${student.kebeleName ?? '-'}\n'
          'Village: ${student.villageName ?? '-'}\n'
          'Account: ${student.accountStatus}',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _editStudentAcademicDetails(student, data);
            },
            child: const Text('Edit academic details'),
          ),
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
    String Function(T) label, {
    required bool Function(T) isActive,
    required Future<void> Function(T, bool) onToggleActive,
  }) {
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
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: isActive(items[index]),
                          onChanged: (active) =>
                              onToggleActive(items[index], active),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => onEdit(items[index]),
                        ),
                      ],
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
  final List<AcademicLevelModel> levels;
  final List<AcademicYearModel> years;
  final List<StudentProfileModel> students;
  const _RegistrationAdminData({
    required this.kebeles,
    required this.villages,
    required this.levels,
    required this.years,
    required this.students,
  });
}

class _AcademicLevelFormResult {
  final String name;
  final String code;
  final String description;
  final int displayOrder;
  const _AcademicLevelFormResult(
    this.name,
    this.code,
    this.description,
    this.displayOrder,
  );
}

class _StudentAcademicFormResult {
  final String levelId;
  final String yearId;
  final String kebeleId;
  final String villageId;
  final String gender;
  const _StudentAcademicFormResult(
    this.levelId,
    this.yearId,
    this.kebeleId,
    this.villageId,
    this.gender,
  );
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
