import 'package:flutter/material.dart';

/// App Colors based on Document 3 (UI/UX Design Specification)
/// Dignified Islamic green, warm gold accents, clean neutral backgrounds.
class AppColors {
  // Primary Islamic Green Palette (Master Prompt: #087A45 Deep Islamic Green)
  static const Color primary = Color(0xFF087A45);
  static const Color primaryDark = Color(0xFF055530);
  static const Color primaryLight = Color.fromRGBO(34, 96, 57, 1);
  static const Color primaryGreen = primary;
  static const Color primaryContainer = Color.fromARGB(255, 62, 47, 47);

  // Secondary Gold / Accent Palette (Master Prompt: #D8B45A Restrained Warm Gold)
  static const Color secondary = Color(0xFFD8B45A);
  static const Color secondaryDark = Color(0xFF9E7E38);
  static const Color secondaryLight = Color.fromARGB(255, 235, 189, 91);
  static const Color goldAccent = Color(0xFFD8B45A);
  static const Color accentGold = Color(0xFFD8B45A);
  static const Color gold = Color(0xFFD8B45A);

  // Neutral Backgrounds (Master Prompt: #F7F9F8 very light neutral)
  static const Color backgroundLight = Color(0xFFF7F9F8);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color dividerLight = Color.fromARGB(255, 175, 203, 240);

  // Dark Mode Palette
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);
  static const Color cardDark = Color(0xFF1E293B);
  static const Color dividerDark = Color(0xFF334155);

  // Deep High-Contrast Text Colors (Master Prompt: #17231E)
  static const Color textPrimaryLight = Color(0xFF17231E); // Crisp dark text
  static const Color textSecondaryLight = Color.fromARGB(
    255,
    43,
    51,
    63,
  ); // Rich dark slate
  static const Color textPrimaryDark = Color(0xFF09090A);
  static const Color textSecondaryDark = Color.fromARGB(255, 19, 19, 20);

  // Vibrant Multicolored Category & Status Palette
  static const Color sapphireBlue = Color(0xFF2563EB);
  static const Color sapphireBg = Color(0xFFEFF6FF);
  static const Color sapphireBorder = Color(0xFFBFDBFE);

  static const Color emeraldGreen = Color.fromARGB(255, 39, 107, 64);
  static const Color emeraldBg = Color.fromARGB(255, 169, 204, 180);
  static const Color emeraldBorder = Color.fromARGB(255, 212, 228, 218);

  static const Color amberGold = Color(0xFFD97706);
  static const Color amberBg = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFFDE68A);

  static const Color amethystPurple = Color(0xFF7C3AED);
  static const Color amethystBg = Color(0xFFF3E8FF);
  static const Color amethystBorder = Color(0xFFDDD6FE);

  static const Color rubyRed = Color(0xFFE11D48);
  static const Color rubyBg = Color(0xFFFFE4E6);
  static const Color rubyBorder = Color(0xFFFECDD3);

  static const Color tealMint = Color(0xFF0D9488);
  static const Color tealBg = Color(0xFFCCFBF1);
  static const Color tealBorder = Color(0xFF99F6E4);

  // Brand Bank Colors
  static const Color cbePurple = Color(0xFF6B21A8);
  static const Color cbeBg = Color(0xFFFAF5FF);
  static const Color awashOrange = Color(0xFFC2410C);
  static const Color awashBg = Color.fromARGB(255, 203, 176, 139);
  static const Color telebirrCyan = Color(0xFF0284C7);
  static const Color telebirrBg = Color(0xFFE0F2FE);

  // Status & Badges (Document 1, 3, 4, Master Prompt)
  static const Color statusPending = Color(0xFFD97706);
  static const Color statusPendingBg = Color(
    0xFFFFF1CC,
  ); // Soft amber for pending
  static const Color statusApproved = Color(0xFF087A45);
  static const Color statusApprovedBg = Color(
    0xFFDDF5E6,
  ); // Soft green for positive status
  static const Color statusRejected = Color(0xFFDC2626);
  static const Color statusRejectedBg = Color(0xFFFEE2E2);
  static const Color statusLocked = Color(0xFF64748B);
}
