import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../../core/models/academic_level_model.dart';
import '../../../core/models/announcement_model.dart';
import '../../../core/models/kebele_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/widgets/app_dropdown.dart';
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

  void _showCreateAnnouncementDialog(BuildContext context, AppLocalizations loc) {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    AnnouncementAudienceType selectedAudience = AnnouncementAudienceType.all;
    String? selectedRefId;
    String? selectedRefName;
    bool publishImmediately = true;
    DateTime? scheduledDate;

    List<AcademicLevelModel> levels = [];
    List<KebeleModel> kebeles = [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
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
                        const Text(
                          'Ergaa Beeksisaa (Message)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: TextField(
                            controller: msgCtrl,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              hintText: 'Qabiyyee beeksisaa asitti barreessaa...',
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),

                    // Audience Selector
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.translate('targetAudienceLabel'),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<AnnouncementAudienceType>(
                              value: selectedAudience,
                              isExpanded: true,
                              items: const [
                                DropdownMenuItem(
                                  value: AnnouncementAudienceType.all,
                                  child: Text('Barattoota Hunda (All Students)'),
                                ),
                                DropdownMenuItem(
                                  value: AnnouncementAudienceType.academicLevel,
                                  child: Text('Sadarkaa Barnootaan (By Academic Level)'),
                                ),
                                DropdownMenuItem(
                                  value: AnnouncementAudienceType.kebele,
                                  child: Text('Gandootaan (By Kebele)'),
                                ),
                              ],
                              onChanged: (val) async {
                                if (val == null) return;
                                setModalState(() {
                                  selectedAudience = val;
                                  selectedRefId = null;
                                  selectedRefName = null;
                                });

                                if (val == AnnouncementAudienceType.academicLevel &&
                                    levels.isEmpty) {
                                  levels = await _locationService.getActiveAcademicLevels();
                                  setModalState(() {});
                                } else if (val == AnnouncementAudienceType.kebele &&
                                    kebeles.isEmpty) {
                                  kebeles = await _locationService.getActiveKebeles();
                                  setModalState(() {});
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                    ),

                    // Specific Audience Target Dropdown
                    if (selectedAudience == AnnouncementAudienceType.academicLevel &&
                        levels.isNotEmpty)
                      AppDropdown<AcademicLevelModel>(
                        label: 'Sadarkaa Filadhu',
                        hintText: 'Sadarkaa barnootaa filadhaa...',
                        prefixIcon: Icons.school_outlined,
                        value: levels.any((l) => l.id == selectedRefId)
                            ? levels.firstWhere((l) => l.id == selectedRefId)
                            : null,
                        items: levels,
                        itemLabelBuilder: (l) => l.name,
                        onChanged: (lvl) {
                          setModalState(() {
                            selectedRefId = lvl?.id;
                            selectedRefName = lvl?.name;
                          });
                        },
                      ),

                    if (selectedAudience == AnnouncementAudienceType.kebele &&
                        kebeles.isNotEmpty)
                      AppDropdown<KebeleModel>(
                        label: 'Ganda Filadhu',
                        hintText: 'Ganda filadhaa...',
                        prefixIcon: Icons.apartment_rounded,
                        value: kebeles.any((k) => k.id == selectedRefId)
                            ? kebeles.firstWhere((k) => k.id == selectedRefId)
                            : null,
                        items: kebeles,
                        itemLabelBuilder: (k) => k.name,
                        onChanged: (keb) {
                          setModalState(() {
                            selectedRefId = keb?.id;
                            selectedRefName = keb?.name;
                          });
                        },
                      ),

                    // Publishing Options (Now vs Schedule)
                    Row(
                      children: [
                        Checkbox(
                          value: publishImmediately,
                          activeColor: const Color(0xFF0D3823),
                          onChanged: (val) {
                            setModalState(() => publishImmediately = val ?? true);
                          },
                        ),
                        Text(
                          loc.translate('publishNow'),
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Submit Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D3823),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        if (titleCtrl.text.trim().isEmpty ||
                            msgCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mata duree fi ergaan dirqama.')),
                          );
                          return;
                        }

                        final authUser = context.read<AuthProvider>().currentUser;
                        final created = await _service.createAnnouncement(
                          title: titleCtrl.text.trim(),
                          message: msgCtrl.text.trim(),
                          adminUserId: authUser?.id ?? 'admin-001',
                          audienceType: selectedAudience,
                          audienceReferenceId: selectedRefId,
                          audienceReferenceName: selectedRefName,
                          status: publishImmediately
                              ? AnnouncementStatus.published
                              : AnnouncementStatus.scheduled,
                          scheduledAt: scheduledDate,
                        );

                        if (created != null && mounted) {
                          Navigator.of(modalCtx).pop();
                          if (modalCtx.mounted) {
                            ScaffoldMessenger.of(modalCtx).showSnackBar(
                              SnackBar(
                                content: Text(loc.translate('announcementPublishedSuccess')),
                                backgroundColor: const Color(0xFF0D3823),
                              ),
                            );
                          }
                          _loadAnnouncements();
                        }
                      },
                      child: Text(
                        publishImmediately ? 'Maxxansi (Publish)' : 'Saganteessi (Schedule)',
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
    final filtered = _announcements.where((a) => a.status == status).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.campaign_outlined, size: 44, color: Colors.grey.shade400),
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

    return RefreshIndicator(
      color: const Color(0xFF0D3823),
      onRefresh: _loadAnnouncements,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = filtered[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF1EC),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Audience: ${item.audienceType.value}',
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
                        style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.message,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (item.status != AnnouncementStatus.archived)
                        TextButton.icon(
                          icon: const Icon(Icons.archive_outlined, size: 16),
                          label: const Text('Archive'),
                          onPressed: () async {
                            await _service.archiveAnnouncement(item.id);
                            _loadAnnouncements();
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline_rounded,
                            size: 18, color: Color(0xFFDC2626)),
                        onPressed: () async {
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
    );
  }
}
