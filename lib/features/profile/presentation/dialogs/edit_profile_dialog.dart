import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/preset_avatars.dart';
import '../../../../core/models/student_profile_model.dart';
import '../../providers/profile_provider.dart';

class EditProfileDialog extends StatefulWidget {
  final StudentProfileModel profile;

  const EditProfileDialog({
    super.key,
    required this.profile,
  });

  static Future<void> show(BuildContext context, StudentProfileModel profile) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditProfileDialog(profile: profile),
    );
  }

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late String _selectedAvatarId;
  String? _customPhotoUrl;
  bool _isUploadingPhoto = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedAvatarId = widget.profile.avatarPreset ?? PresetAvatars.avatars.first.id;
    _customPhotoUrl = widget.profile.profilePhotoUrl;
  }

  void _simulatePhotoUpload() async {
    setState(() => _isUploadingPhoto = true);
    // Simulate gallery picking, file type/size validation & compression
    await Future.delayed(const Duration(milliseconds: 900));

    if (mounted) {
      setState(() {
        _isUploadingPhoto = false;
        _customPhotoUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text('Suuraan milkaa\'inaan filatamee qophaa\'eera.'),
            ],
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _removePhoto() {
    setState(() {
      _customPhotoUrl = null;
    });
  }

  void _saveChanges() async {
    setState(() => _isSaving = true);
    final profileProv = context.read<ProfileProvider>();

    if (_customPhotoUrl != null && _customPhotoUrl!.isNotEmpty) {
      await profileProv.setCustomPhoto(_customPhotoUrl!);
    } else {
      await profileProv.selectAvatarPreset(_selectedAvatarId);
    }

    if (mounted) {
      setState(() => _isSaving = false);
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profaayiliin keessan milkaa\'inaan haaromeera!'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Drag Handle
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title and Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.manage_accounts_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Flexible(
                          child: Text(
                            'Profaayilii Haaromsi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.textPrimaryLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Current Avatar / Photo Preview
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: _customPhotoUrl != null
                            ? Colors.grey.shade200
                            : PresetAvatars.getById(_selectedAvatarId).backgroundColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.18),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: _customPhotoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                _customPhotoUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.person_rounded,
                                  size: 52,
                                  color: AppColors.primary,
                                ),
                              ),
                            )
                          : Icon(
                              PresetAvatars.getById(_selectedAvatarId).icon,
                              size: 50,
                              color: PresetAvatars.getById(_selectedAvatarId).primaryColor,
                            ),
                    ),
                    if (_isUploadingPhoto)
                      const Positioned.fill(
                        child: CircleAvatar(
                          backgroundColor: Colors.black45,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Photo Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _isUploadingPhoto ? null : _simulatePhotoUpload,
                    icon: const Icon(Icons.photo_camera_rounded, size: 16),
                    label: const Text(
                      'Suuraa Fe\'i (Upload)',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  if (_customPhotoUrl != null) ...[
                    const SizedBox(width: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.rubyRed,
                      ),
                      onPressed: _removePhoto,
                      icon: const Icon(Icons.delete_outline_rounded, size: 16),
                      label: const Text('Haqi', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),

              // 2. Preset Avatars Grid
              const Text(
                'Filannoo 2: Mallattoo Barataa Filadhu (Preset Avatars)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryLight,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 72,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: PresetAvatars.avatars.length,
                  itemBuilder: (context, index) {
                    final avatar = PresetAvatars.avatars[index];
                    final isSelected = _customPhotoUrl == null && _selectedAvatarId == avatar.id;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _customPhotoUrl = null;
                          _selectedAvatarId = avatar.id;
                        });
                      },
                      child: Container(
                        width: 64,
                        margin: const EdgeInsets.only(right: 10),
                        decoration: BoxDecoration(
                          color: avatar.backgroundColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            width: isSelected ? 3 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                              : null,
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(avatar.icon, color: avatar.primaryColor, size: 30),
                            if (isSelected)
                              const Positioned(
                                bottom: 2,
                                right: 2,
                                child: CircleAvatar(
                                  radius: 9,
                                  backgroundColor: AppColors.primary,
                                  child: Icon(Icons.check, size: 12, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),

              // 3. Administrator Controlled Fields Notice
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.lock_rounded,
                      color: Color(0xFFB45309),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Odeeffannoowwan Eegaman (Protected Fields)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF78350F),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Lakk. Barataa (${widget.profile.studentIdNumber}), Ganda, Mandhee, fi Sadarkaan barnootaa bulchiinsaan qofa jijjiiramu. Jijjiirraadhaaf "Jijjiirraa Gaafadhu" fayyadamaa.',
                            style: const TextStyle(
                              fontSize: 11,
                              height: 1.4,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Save Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSaving ? null : _saveChanges,
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Jijjiirraa Olkaa\'i (Save Changes)',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
