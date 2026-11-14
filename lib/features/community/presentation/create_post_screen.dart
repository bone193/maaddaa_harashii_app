import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/models/community_post_model.dart';
import '../../../core/models/staff_permission_model.dart';
import '../../../core/models/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../services/community_service.dart';
import '../services/staff_permission_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _descCtrl = TextEditingController();
  final TextEditingController _mediaUrlCtrl = TextEditingController();

  // Achievement fields
  bool _isAchievement = false;
  final TextEditingController _studentNameCtrl = TextEditingController();
  final TextEditingController _rankingCtrl = TextEditingController();
  final TextEditingController _scoreCtrl = TextEditingController();
  String _badgeType = 'goldCup';
  bool _consentObtained = true;

  CommunityCategory _selectedCategory = CommunityCategory.generalEducational;
  CommunityAudienceType _selectedAudience = CommunityAudienceType.all;
  String? _audienceRefName;
  CommunityMediaType _selectedMediaType = CommunityMediaType.textOnly;
  DateTime? _scheduledDate;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _mediaUrlCtrl.dispose();
    _studentNameCtrl.dispose();
    _rankingCtrl.dispose();
    _scoreCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isAchievement && !_consentObtained) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hayyama barataa/maatii argachuu mirkaneessaa.'),
          backgroundColor: AppColors.rubyRed,
        ),
      );
      return;
    }

    final authProv = context.read<AuthProvider>();
    final user = authProv.currentUser;
    final staffService = StaffPermissionService();

    final userId = user?.id ?? 'teacher_01';
    final userName = user?.fullName ?? 'Barsiisaa';
    final userRole = user?.role ?? UserRole.teacher;

    final canPublishDirectly = userRole == UserRole.admin ||
        staffService.hasPermission(userId, StaffPermission.publishCommunityPostsDirectly);

    setState(() => _isSubmitting = true);

    CommunityAchievementDetails? ach;
    if (_isAchievement && _studentNameCtrl.text.trim().isNotEmpty) {
      ach = CommunityAchievementDetails(
        studentName: _studentNameCtrl.text.trim(),
        ranking: _rankingCtrl.text.trim().isNotEmpty ? _rankingCtrl.text.trim() : null,
        score: double.tryParse(_scoreCtrl.text.trim()),
        badgeType: _badgeType,
        consentObtained: _consentObtained,
      );
    }

    final mediaList = _mediaUrlCtrl.text.trim().isNotEmpty
        ? [_mediaUrlCtrl.text.trim()]
        : <String>[];

    await CommunityService().createPost(
      authorId: userId,
      authorName: userName,
      authorRole: userRole,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _isAchievement
          ? CommunityCategory.studentAchievements
          : _selectedCategory,
      mediaType: mediaList.isNotEmpty ? _selectedMediaType : CommunityMediaType.textOnly,
      mediaUrls: mediaList,
      audienceType: _selectedAudience,
      audienceReferenceName: _audienceRefName,
      scheduledAt: _scheduledDate,
      achievement: ach,
      submitForApproval: !canPublishDirectly,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            canPublishDirectly
                ? 'Postiin milkaa\'inaan maxxanfameera!'
                : 'Postiin qulqullaa\'uuf Adminitti ergameera.',
          ),
          backgroundColor: AppColors.primary,
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final user = authProv.currentUser;
    final staffService = StaffPermissionService();

    final canPublishDirectly = user?.role == UserRole.admin ||
        staffService.hasPermission(
          user?.id ?? '',
          StaffPermission.publishCommunityPostsDirectly,
        );

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          loc.translate('createPostTitle'),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Permission Badge
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: canPublishDirectly
                      ? AppColors.primaryContainer
                      : const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: canPublishDirectly
                        ? AppColors.primary.withOpacity(0.4)
                        : AppColors.goldAccent,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      canPublishDirectly
                          ? Icons.verified_user_rounded
                          : Icons.hourglass_top_rounded,
                      color: canPublishDirectly ? AppColors.primary : const Color(0xFFB45309),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        canPublishDirectly
                            ? loc.translate('directPublishingAuthorized')
                            : loc.translate('approvalRequiredNotice'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: canPublishDirectly
                              ? AppColors.primaryDark
                              : const Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Title Field
              TextFormField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: loc.translate('postTitleLabel'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? loc.translate('requiredField')
                    : null,
              ),
              const SizedBox(height: 14),

              // Description Field
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: loc.translate('postDescriptionLabel'),
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? loc.translate('requiredField')
                    : null,
              ),
              const SizedBox(height: 14),

              // Category Selector
              DropdownButtonFormField<CommunityCategory>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: loc.translate('categoryLabel'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: CommunityCategory.values.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(cat.value.replaceAll('_', ' ').toUpperCase()),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _selectedCategory = val;
                      _isAchievement = val == CommunityCategory.studentAchievements;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),

              // Target Audience Selector (Section 3 Requirement)
              DropdownButtonFormField<CommunityAudienceType>(
                value: _selectedAudience,
                decoration: InputDecoration(
                  labelText: loc.translate('targetAudienceLabel'),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                items: const [
                  DropdownMenuItem(
                    value: CommunityAudienceType.all,
                    child: Text('Barattoota Hunda (All Students)'),
                  ),
                  DropdownMenuItem(
                    value: CommunityAudienceType.academicLevel,
                    child: Text('Sadarkaa Barnootaa (Selected Level)'),
                  ),
                  DropdownMenuItem(
                    value: CommunityAudienceType.course,
                    child: Text('Koorsii Murtaa\'e (Selected Course)'),
                  ),
                  DropdownMenuItem(
                    value: CommunityAudienceType.studentGroup,
                    child: Text('Garee Barattootaa (Selected Group)'),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedAudience = val);
                },
              ),
              const SizedBox(height: 14),

              // Media URL & Media Type
              TextFormField(
                controller: _mediaUrlCtrl,
                decoration: InputDecoration(
                  labelText: loc.translate('mediaUrlLabel'),
                  hintText: 'https://...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  filled: true,
                  fillColor: Colors.white,
                  suffixIcon: DropdownButtonHideUnderline(
                    child: DropdownButton<CommunityMediaType>(
                      value: _selectedMediaType,
                      items: const [
                        DropdownMenuItem(
                          value: CommunityMediaType.image,
                          child: Icon(Icons.image, size: 20, color: AppColors.primary),
                        ),
                        DropdownMenuItem(
                          value: CommunityMediaType.video,
                          child: Icon(Icons.video_collection, size: 20, color: AppColors.primary),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedMediaType = val);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Achievement Toggle Card (Section 3: Achievement Posts)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _isAchievement ? AppColors.goldAccent : const Color(0xFFE2E8F0),
                    width: _isAchievement ? 1.5 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        loc.translate('isAchievementPost'),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
                      subtitle: Text(
                        loc.translate('isAchievementPostDesc'),
                        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                      value: _isAchievement,
                      activeColor: AppColors.primary,
                      onChanged: (val) => setState(() => _isAchievement = val),
                    ),
                    if (_isAchievement) ...[
                      const Divider(),
                      TextFormField(
                        controller: _studentNameCtrl,
                        decoration: InputDecoration(
                          labelText: loc.translate('studentFullNameLabel'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _rankingCtrl,
                              decoration: InputDecoration(
                                labelText: loc.translate('rankingLabel'),
                                hintText: 'Sadarkaa 1ffaa',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _scoreCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: loc.translate('scorePercentLabel'),
                                suffixText: '%',
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          loc.translate('consentObtainedCheckbox'),
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                        value: _consentObtained,
                        activeColor: AppColors.primary,
                        onChanged: (val) => setState(() => _consentObtained = val ?? true),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(
                          canPublishDirectly
                              ? Icons.send_rounded
                              : Icons.assignment_turned_in_rounded,
                        ),
                  label: Text(
                    canPublishDirectly
                        ? loc.translate('publishDirectlyBtn')
                        : loc.translate('submitForApprovalBtn'),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
