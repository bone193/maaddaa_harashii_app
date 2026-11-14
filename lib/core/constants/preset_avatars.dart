import 'package:flutter/material.dart';

class PresetAvatar {
  final String id;
  final String label;
  final Color primaryColor;
  final Color backgroundColor;
  final IconData icon;

  const PresetAvatar({
    required this.id,
    required this.label,
    required this.primaryColor,
    required this.backgroundColor,
    required this.icon,
  });

  String get name => label;
}

class PresetAvatars {
  static List<PresetAvatar> get all => avatars;

  static const List<PresetAvatar> avatars = [
    PresetAvatar(
      id: 'avatar_student_green',
      label: 'Barataa (Green)',
      primaryColor: Color(0xFF087A45),
      backgroundColor: Color(0xFFDCFCE7),
      icon: Icons.school_rounded,
    ),
    PresetAvatar(
      id: 'avatar_student_female',
      label: 'Barattuu (Emerald)',
      primaryColor: Color(0xFF059669),
      backgroundColor: Color(0xFFD1FAE5),
      icon: Icons.face_3_rounded,
    ),
    PresetAvatar(
      id: 'avatar_qari',
      label: 'Qur\'aana Qari',
      primaryColor: Color(0xFF1D4ED8),
      backgroundColor: Color(0xFFDBEAFE),
      icon: Icons.menu_book_rounded,
    ),
    PresetAvatar(
      id: 'avatar_talibul_ilm',
      label: 'Talibul Ilm (Gold)',
      primaryColor: Color(0xFFB45309),
      backgroundColor: Color(0xFFFEF3C7),
      icon: Icons.auto_stories_rounded,
    ),
    PresetAvatar(
      id: 'avatar_graduate',
      label: 'Eebbifamaa',
      primaryColor: Color(0xFF064E3B),
      backgroundColor: Color(0xFFECFDF5),
      icon: Icons.workspace_premium_rounded,
    ),
    PresetAvatar(
      id: 'avatar_ilm_light',
      label: 'Ifa Beekumsaa',
      primaryColor: Color(0xFF6D28D9),
      backgroundColor: Color(0xFFEDE9FE),
      icon: Icons.lightbulb_outline_rounded,
    ),
  ];

  static PresetAvatar getById(String? id) {
    if (id == null || id.isEmpty) return avatars.first;
    return avatars.firstWhere(
      (a) => a.id == id,
      orElse: () => avatars.first,
    );
  }
}
