import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/academic_level_model.dart';
import '../../../core/models/academic_year_model.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/kebele_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/village_model.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../auth/providers/auth_provider.dart';
import '../../auth/services/location_service.dart';
import '../services/announcements_service.dart';

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  State<AdminAnnouncementsScreen> createState() =>
      _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState extends State<AdminAnnouncementsScreen>
    with SingleTickerProviderStateMixin {
  final AnnouncementsService _service = AnnouncementsService();
  final LocationService _locationService = LocationService();

  late TabController _tabController;
  List<AnnouncementModel> _announcements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAnnouncements();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAnnouncements() async {
    setState(() => _isLoading = true);
    final list = await _service.getAdminAnnouncements();
    if (mounted) {
      setState(() {
        _announcements = list;
        _isLoading = false;
      });
    }
  }

  Future<void> _showCreateAnnouncementDialog(
    BuildContext context,
    AppLocalizations loc,
  ) async {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    String? selectedGender;
    String? selectedLevelId;
    String? selectedYearId;
    String? selectedKebeleId;
    String? selectedVillageId;
    final recipientStatuses = <String>{};
    bool publishImmediately = true;
    final targetOptionsFuture =
        Future.wait<dynamic>([
          _locationService.getActiveAcademicLevels(),
          _locationService.getActiveAcademicYears(),
          _locationService.getActiveKebeles(),
          _locationService.getAllActiveVillages(),
        ]).then(
          (values) => _AnnouncementTargetOptions(
            levels: values[0] as List<AcademicLevelModel>,
            years: values[1] as List<AcademicYearModel>,
            kebeles: values[2] as List<KebeleModel>,
            villages: values[3] as List<VillageModel>,
          ),
        );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return FutureBuilder<_AnnouncementTargetOptions>(
          future: targetOptionsFuture,
          builder: (modalCtx, optionsSnapshot) {
            if (optionsSnapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 280,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (optionsSnapshot.hasError || !optionsSnapshot.hasData) {
              return SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    loc.translate('announcementTargetOptionsLoadFailed'),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            final targetOptions = optionsSnapshot.data!;
            return StatefulBuilder(
              builder: (modalCtx, setModalState) {
                final availableVillages = targetOptions.villages
                    .where(
                      (village) =>
                          selectedKebeleId == null ||
                          village.kebeleId == selectedKebeleId,
                    )
                    .toList();

                Widget targetDropdown({
                  required String label,
                  required String? value,
                  required Map<String, String> choices,
                  required ValueChanged<String?> onChanged,
                }) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: DropdownButtonFormField<String>(
                      initialValue: value ?? '',
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: label,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(loc.translate('announcementFilterAll')),
                        ),
                        ...choices.entries.map(
                          (entry) => DropdownMenuItem(
                            value: entry.key,
                            child: Text(
                              entry.value,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (value) => onChanged(
                        value == null || value.isEmpty ? null : value,
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: EdgeInsets.only(
                    left: 20,
                    right: 20,
                    top: 20,
                    bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              loc.translate('createAnnouncementBtn'),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D3823),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () => Navigator.of(modalCtx).pop(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Title Field
                        AppTextField(
                          controller: titleCtrl,
                          label: 'Mata Duree (Title)',
                          hintText: 'Mata duree beeksisaa galchaa...',
                          prefixIcon: Icons.title_rounded,
                        ),

                        // Message Field
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Ergaa Beeksisaa (Message)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary(context),
                              ),
                            ),
                            SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardBg(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFCBD5E1),
                                ),
                              ),
                              child: TextField(
                                controller: msgCtrl,
                                maxLines: 4,
                                decoration: const InputDecoration(
                                  hintText:
                                      'Qabiyyee beeksisaa asitti barreessaa...',
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            SizedBox(height: 14),
                          ],
                        ),

                        Text(
                          loc.translate('targetAudienceLabel'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loc.translate('announcementTargetFiltersHint'),
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 10),
                        targetDropdown(
                          label: loc.translate('announcementFilterGender'),
                          value: selectedGender,
                          choices: {
                            'male': loc.translate('genderMale'),
                            'female': loc.translate('genderFemale'),
                          },
                          onChanged: (value) =>
                              setModalState(() => selectedGender = value),
                        ),
                        targetDropdown(
                          label: loc.translate(
                            'announcementFilterAcademicLevel',
                          ),
                          value: selectedLevelId,
                          choices: {
                            for (final level in targetOptions.levels)
                              level.id: level.name,
                          },
                          onChanged: (value) =>
                              setModalState(() => selectedLevelId = value),
                        ),
                        targetDropdown(
                          label: loc.translate(
                            'announcementFilterAcademicYear',
                          ),
                          value: selectedYearId,
                          choices: {
                            for (final year in targetOptions.years)
                              year.id: year.name,
                          },
                          onChanged: (value) =>
                              setModalState(() => selectedYearId = value),
                        ),
                        targetDropdown(
                          label: loc.translate('announcementFilterKebele'),
                          value: selectedKebeleId,
                          choices: {
                            for (final kebele in targetOptions.kebeles)
                              kebele.id: kebele.name,
                          },
                          onChanged: (value) => setModalState(() {
                            selectedKebeleId = value;
                            if (selectedVillageId != null &&
                                !targetOptions.villages.any(
                                  (village) =>
                                      village.id == selectedVillageId &&
                                      village.kebeleId == value,
                                )) {
                              selectedVillageId = null;
                            }
                          }),
                        ),
                        targetDropdown(
                          label: loc.translate('announcementFilterVillage'),
                          value: selectedVillageId,
                          choices: {
                            for (final village in availableVillages)
                              village.id: village.name,
                          },
                          onChanged: (value) =>
                              setModalState(() => selectedVillageId = value),
                        ),
                        SizedBox(height: 2),
                        Text(
                          loc.translate('announcementChooseRecipientStatuses'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        Wrap(
                          spacing: 4,
                          children:
                              {
                                'active': loc.translate(
                                  'recipientStatusActive',
                                ),
                                'pending': loc.translate(
                                  'recipientStatusPending',
                                ),
                                'suspended': loc.translate(
                                  'recipientStatusSuspended',
                                ),
                                'deactivated': loc.translate(
                                  'recipientStatusDeactivated',
                                ),
                              }.entries.map((entry) {
                                return FilterChip(
                                  label: Text(entry.value),
                                  selected: recipientStatuses.contains(
                                    entry.key,
                                  ),
                                  onSelected: (selected) => setModalState(() {
                                    if (selected) {
                                      recipientStatuses.add(entry.key);
                                    } else {
                                      recipientStatuses.remove(entry.key);
                                    }
                                  }),
                                );
                              }).toList(),
                        ),
                        if (recipientStatuses.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              loc.translate(
                                'announcementRecipientStatusesRequired',
                              ),
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: publishImmediately,
                          activeColor: AppColors.primary,
                          title: Text(loc.translate('publishNow')),
                          subtitle: publishImmediately
                              ? null
                              : Text(
                                  loc.translate(
                                    'announcementSchedulingDisabled',
                                  ),
                                ),
                          onChanged: (value) => setModalState(
                            () => publishImmediately = value ?? false,
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Submit Button
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            if (titleCtrl.text.trim().isEmpty ||
                                msgCtrl.text.trim().isEmpty) {
                              ScaffoldMessenger.of(modalCtx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    loc.translate(
                                      'announcementTitleMessageRequired',
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }
                            if (recipientStatuses.isEmpty) {
                              ScaffoldMessenger.of(modalCtx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    loc.translate(
                                      'announcementRecipientStatusesRequired',
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }

                            final authUser = context
                                .read<AuthProvider>()
                                .currentUser;
                            if (authUser == null || authUser.id.isEmpty) {
                              ScaffoldMessenger.of(modalCtx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    loc.translate(
                                      'announcementAdminSessionRequired',
                                    ),
                                  ),
                                ),
                              );
                              return;
                            }
                            final created = await _service.createAnnouncement(
                              title: titleCtrl.text.trim(),
                              message: msgCtrl.text.trim(),
                              adminUserId: authUser.id,
                              audienceType:
                                  AnnouncementAudienceType.studentGroup,
                              audienceGender: selectedGender,
                              audienceAcademicLevelId: selectedLevelId,
                              audienceAcademicYearId: selectedYearId,
                              audienceKebeleId: selectedKebeleId,
                              audienceVillageId: selectedVillageId,
                              recipientAccountStatuses: recipientStatuses
                                  .toList(),
                              status: publishImmediately
                                  ? AnnouncementStatus.published
                                  : AnnouncementStatus.draft,
                            );

                            if (!mounted || !modalCtx.mounted) return;
                            if (created == null) {
                              ScaffoldMessenger.of(modalCtx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    loc.translate('announcementSaveFailed'),
                                  ),
                                ),
                              );
                              return;
                            }
                            Navigator.of(modalCtx).pop();
                            final message = !publishImmediately
                                ? loc.translate('announcementDraftSaved')
                                : created.status == AnnouncementStatus.published
                                ? loc.translate('announcementPublishedSuccess')
                                : loc.translate(
                                    'announcementDraftPublishFailed',
                                  );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(message),
                                backgroundColor: AppColors.primary,
                              ),
                            );
                            _loadAnnouncements();
                          },
                          child: Text(
                            publishImmediately
                                ? loc.translate('publishNow')
                                : '${loc.translate('save')} ${loc.translate('draft')}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
    titleCtrl.dispose();
    msgCtrl.dispose();
  }

  String _adminSearchQuery = '';
  AnnouncementAudienceType? _adminAudienceFilter;

  Future<bool> _confirmAction({
    required String title,
    required String message,
    String confirmLabel = 'Mirkaneessi',
    bool isDestructive = false,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Dhiisi'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive
                  ? const Color(0xFFDC2626)
                  : AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _showEditAnnouncementDialog(AnnouncementModel existing) async {
    final loc = AppLocalizations.of(context);
    final titleCtrl = TextEditingController(text: existing.title);
    final msgCtrl = TextEditingController(text: existing.message);
    var selectedAudienceType = existing.audienceType;
    var selectedLevelId = existing.audienceAcademicLevelId ??
        (existing.audienceType == AnnouncementAudienceType.academicLevel
            ? existing.audienceReferenceId
            : null);
    var selectedCourseId =
        existing.audienceType == AnnouncementAudienceType.course
            ? existing.audienceReferenceId
            : null;
    final levels = await LocationService().getActiveAcademicLevels();
    if (!mounted) {
      titleCtrl.dispose();
      msgCtrl.dispose();
      return;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Beeksisa Gulaali (Edit)',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary(context),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(modalCtx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: titleCtrl,
                      label: 'Mata Duree (Title)',
                      hintText: 'Mata duree beeksisaa galchaa...',
                      prefixIcon: Icons.title_rounded,
                    ),
                    TextField(
                      controller: msgCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Ergaa Beeksisaa (Message)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<AnnouncementAudienceType>(
                      value: selectedAudienceType,
                      decoration: InputDecoration(
                        labelText: loc.translate('targetAudienceLabel'),
                        border: const OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: AnnouncementAudienceType.all,
                          child: Text('Barattoota Hunda (All)'),
                        ),
                        DropdownMenuItem(
                          value: AnnouncementAudienceType.academicLevel,
                          child: Text('Sadarkaa Barnootaa (Level)'),
                        ),
                        DropdownMenuItem(
                          value: AnnouncementAudienceType.course,
                          child: Text('Koorsii (Course)'),
                        ),
                        DropdownMenuItem(
                          value: AnnouncementAudienceType.studentGroup,
                          child: Text('Garee Barattootaa (Group)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedAudienceType = val);
                        }
                      },
                    ),
                    if (selectedAudienceType ==
                        AnnouncementAudienceType.academicLevel) ...[
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        initialValue: levels.any((l) => l.id == selectedLevelId)
                            ? selectedLevelId
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Sadarkaa Filadhu',
                          border: OutlineInputBorder(),
                        ),
                        items: levels
                            .map(
                              (l) => DropdownMenuItem(
                                value: l.id,
                                child: Text(l.name),
                              ),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setModalState(() => selectedLevelId = val),
                      ),
                    ],
                    if (selectedAudienceType ==
                        AnnouncementAudienceType.course) ...[
                      const SizedBox(height: 10),
                      TextFormField(
                        initialValue: selectedCourseId ?? '',
                        decoration: const InputDecoration(
                          labelText: 'Course ID',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (val) => selectedCourseId = val.trim(),
                      ),
                    ],
                    const SizedBox(height: 18),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty ||
                            msgCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(modalCtx).showSnackBar(
                            SnackBar(
                              content: Text(
                                loc.translate(
                                  'announcementTitleMessageRequired',
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        String? refId;
                        String? refName;
                        if (selectedAudienceType ==
                            AnnouncementAudienceType.academicLevel) {
                          refId = selectedLevelId;
                          refName = levels
                              .where((l) => l.id == selectedLevelId)
                              .map((l) => l.name)
                              .firstOrNull;
                        } else if (selectedAudienceType ==
                            AnnouncementAudienceType.course) {
                          refId = selectedCourseId;
                        }
                        final updated = await _service.updateAnnouncement(
                          announcementId: existing.id,
                          title: titleCtrl.text.trim(),
                          message: msgCtrl.text.trim(),
                          audienceType: selectedAudienceType,
                          audienceReferenceId: refId ?? existing.audienceReferenceId,
                          audienceReferenceName:
                              refName ?? existing.audienceReferenceName,
                          audienceAcademicLevelId: selectedLevelId,
                        );
                        if (!mounted || !modalCtx.mounted) return;
                        Navigator.of(modalCtx).pop();
                        if (updated != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Beeksisni haareffameera.'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                          _loadAnnouncements();
                        }
                      },
                      child: const Text(
                        'Olkaa\'i (Save Changes)',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    titleCtrl.dispose();
    msgCtrl.dispose();
  }

  Future<void> _showAnnouncementDetailsModal(AnnouncementModel item) async {
    final records = _service.getReadRecords(item.id);
    final ackCount = records.where((r) => r.isAcknowledged).length;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Chip(
                    label: Text(
                      'Preview as Student • ${item.status.name.toUpperCase()}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.message,
                style: TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textSecondary(context),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              Text(
                'Audience: ${item.audienceReferenceName ?? item.audienceType.value}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Dubbisame (Reads): ${records.length} • Mirkanaa\'e (Ack): $ackCount',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProv = context.watch<AuthProvider>();
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final user = authProv.currentUser;

    // Strict Role-based access protection
    final bool isAdmin = user != null && user.role == UserRole.admin;

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF9F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0D3823),
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            loc.translate('adminAnnouncementsTitle'),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottom: isAdmin
              ? TabBar(
                  controller: _tabController,
                  indicatorColor: const Color(0xFFC5A059),
                  indicatorWeight: 3,
                  labelColor: const Color(0xFFC5A059),
                  unselectedLabelColor: Colors.white70,
                  tabs: const [
                    Tab(text: 'Maxxanfame'),
                    Tab(text: 'Saganteeffame'),
                    Tab(text: 'Wixinee'),
                    Tab(text: 'Kuufama'),
                  ],
                )
              : null,
        ),
        body: !isAdmin
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 64,
                        color: Color(0xFFDC2626),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Eeyyama Bulchaa Qofa (Admin Access Required)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0D3823),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loc.translate('accessDeniedAdmin'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF0D3823)),
              )
            : TabBarView(
                controller: _tabController,
                children: [
                  _buildAnnouncementList(AnnouncementStatus.published),
                  _buildAnnouncementList(AnnouncementStatus.scheduled),
                  _buildAnnouncementList(AnnouncementStatus.draft),
                  _buildAnnouncementList(AnnouncementStatus.archived),
                ],
              ),
        floatingActionButton: isAdmin
            ? FloatingActionButton.extended(
                backgroundColor: const Color(0xFF0D3823),
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add_rounded),
                label: Text(loc.translate('createAnnouncementBtn')),
                onPressed: () => _showCreateAnnouncementDialog(context, loc),
              )
            : null,
      ),
    );
  }

  Widget _buildAnnouncementList(AnnouncementStatus status) {
    final statusItems = _announcements.where((a) => a.status == status).toList();

    if (statusItems.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.campaign_outlined,
                size: 44,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              Text(
                'Beeksisni haala kanaan jiru hin jiru.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = statusItems.where((item) {
      final matchesAudience = _adminAudienceFilter == null ||
          item.audienceType == _adminAudienceFilter;
      final q = _adminSearchQuery.trim().toLowerCase();
      final matchesSearch = q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.message.toLowerCase().contains(q);
      return matchesAudience && matchesSearch;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Barbaadi (Search)...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    isDense: true,
                    filled: true,
                    fillColor: AppColors.cardBg(context),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: AppColors.border(context)),
                    ),
                  ),
                  onChanged: (val) => setState(() => _adminSearchQuery = val),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<AnnouncementAudienceType?>(
                icon: Icon(
                  Icons.filter_list_rounded,
                  color: _adminAudienceFilter != null
                      ? AppColors.primary
                      : AppColors.textSecondary(context),
                ),
                onSelected: (val) =>
                    setState(() => _adminAudienceFilter = val),
                itemBuilder: (_) => [
                  const PopupMenuItem(value: null, child: Text('Hunda (All)')),
                  ...AnnouncementAudienceType.values.map(
                    (t) => PopupMenuItem(value: t, child: Text(t.value)),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: _loadAnnouncements,
            child: filtered.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 80),
                      Center(
                        child: Text(
                          'Beeksisni barbaadame hin argamne.',
                          style: TextStyle(
                            color: AppColors.textSecondary(context),
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = filtered[index];
          const statusLabels = {
            'active': 'Active',
            'pending': 'Pending',
            'suspended': 'Suspended',
            'deactivated': 'Deactivated',
          };
          final audienceLabel =
              item.audienceType == AnnouncementAudienceType.studentGroup
              ? 'Custom group • ${item.recipientAccountStatuses.map((status) => statusLabels[status] ?? status).join(', ')}'
              : item.audienceType.value;
          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1EC),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Audience: $audienceLabel',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D3823),
                          ),
                        ),
                      ),
                      Text(
                        item.publishedAt != null
                            ? '${item.publishedAt!.day}/${item.publishedAt!.month}/${item.publishedAt!.year}'
                            : 'Wixinee',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    item.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary(context),
                    ),
                  ),
                  SizedBox(height: 6),
                  Text(
                    item.message,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.textSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'Ilaali (Preview / Stats)',
                        icon: const Icon(Icons.visibility_outlined, size: 18),
                        onPressed: () => _showAnnouncementDetailsModal(item),
                      ),
                      IconButton(
                        tooltip: 'Gulaali (Edit)',
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        onPressed: () => _showEditAnnouncementDialog(item),
                      ),
                      if (item.status == AnnouncementStatus.draft)
                        TextButton.icon(
                          icon: const Icon(Icons.publish_rounded, size: 16),
                          label: const Text('Publish'),
                          onPressed: () async {
                            final ok = await _confirmAction(
                              title: 'Beeksisa Maxxansi?',
                              message:
                                  'Beeksisa "${item.title}" barattootaaf maxxansuun erguu barbaadduu?',
                              confirmLabel: 'Maxxansi',
                            );
                            if (!ok) return;
                            await _service.broadcastAnnouncement(item.id);
                            _loadAnnouncements();
                          },
                        ),
                      if (item.status == AnnouncementStatus.published)
                        TextButton.icon(
                          icon: const Icon(Icons.unpublished_outlined, size: 16),
                          label: const Text('Unpublish'),
                          onPressed: () async {
                            final ok = await _confirmAction(
                              title: 'Maxxansa Haqi?',
                              message:
                                  'Beeksisa "${item.title}" gara drafttti deebisuun dhoksuu barbaadduu?',
                              confirmLabel: 'Deebisi',
                            );
                            if (!ok) return;
                            await _service.unpublishAnnouncement(item.id);
                            _loadAnnouncements();
                          },
                        ),
                      if (item.status == AnnouncementStatus.archived)
                        TextButton.icon(
                          icon: const Icon(Icons.restore_rounded, size: 16),
                          label: const Text('Restore'),
                          onPressed: () async {
                            await _service.reactivateAnnouncement(item.id);
                            _loadAnnouncements();
                          },
                        ),
                      if (item.status != AnnouncementStatus.archived)
                        TextButton.icon(
                          icon: const Icon(Icons.archive_outlined, size: 16),
                          label: const Text('Archive'),
                          onPressed: () async {
                            final ok = await _confirmAction(
                              title: 'Kuusaa keessa kaa\'i?',
                              message:
                                  'Beeksisa "${item.title}" kuusaa (Archive) keessa galchuu barbaadduu?',
                              confirmLabel: 'Archive',
                            );
                            if (!ok) return;
                            await _service.archiveAnnouncement(item.id);
                            _loadAnnouncements();
                          },
                        ),
                      IconButton(
                        tooltip: 'Haqi (Delete)',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Color(0xFFDC2626),
                        ),
                        onPressed: () async {
                          final ok = await _confirmAction(
                            title: 'Beeksisa Haqi?',
                            message:
                                'Beeksisa "${item.title}" guutummaatti haquu barbaadduu? Gochi kun hin deebi\'u.',
                            confirmLabel: 'Haqi',
                            isDestructive: true,
                          );
                          if (!ok) return;
                          await _service.deleteAnnouncement(item.id);
                          _loadAnnouncements();
                        },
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
        ),
      ],
    );
  }
}

class _AnnouncementTargetOptions {
  final List<AcademicLevelModel> levels;
  final List<AcademicYearModel> years;
  final List<KebeleModel> kebeles;
  final List<VillageModel> villages;

  const _AnnouncementTargetOptions({
    required this.levels,
    required this.years,
    required this.kebeles,
    required this.villages,
  });
}
