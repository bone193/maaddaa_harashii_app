import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/preset_avatars.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/localization/language_provider.dart';
import '../../auth/presentation/welcome_gateway_screen.dart';
import '../../auth/providers/auth_provider.dart';
import '../../courses/presentation/courses_list_screen.dart';
import '../../courses/presentation/widgets/mini_audio_player_bar.dart';
import '../../courses/providers/courses_provider.dart';
import '../../notifications/presentation/widgets/notification_bell_icon.dart';
import '../../notifications/providers/notifications_provider.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../profile/providers/profile_provider.dart';
import 'beeksisa_screen.dart';
import 'deggersa_screen.dart';
import 'home_dashboard_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  /// Keeps the visitor route student-facing even if an old authenticated
  /// session is restored while the route is being opened.
  final bool guestOnly;

  const MainNavigationScreen({super.key, this.guestOnly = false});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthProvider>().currentUser;
      final userId = user?.id ?? 'student_001';
      context.read<NotificationsProvider>().initialize(userId);
      final profileProv = context.read<ProfileProvider>();
      if (profileProv.profile == null) {
        profileProv.loadProfile(userId, context.read<AuthProvider>().currentProfile);
      }
    });
  }

  void _showExitConfirmation(BuildContext context, AppLocalizations loc) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.logout_rounded, color: AppColors.primary, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                loc.translate('confirmLogout'),
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          loc.translate('confirmLogoutDesc'),
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              loc.translate('cancel'),
              style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => const WelcomeGatewayScreen(),
                ),
              );
            },
            child: Text(
              loc.translate('logoutConfirmBtn'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final loc = AppLocalizations.of(context);
    final authProv = context.watch<AuthProvider>();
    final isGuestView = widget.guestOnly || authProv.isVisitor;
    final user = authProv.currentUser;
    final profileProv = context.watch<ProfileProvider>();
    final notifProv = context.watch<NotificationsProvider>();
    final coursesProv = context.watch<CoursesProvider>();
    final unreadCount = notifProv.unreadCount;

    final liveProfile = profileProv.profile ?? authProv.currentProfile;
    final String studentName = (liveProfile != null &&
            liveProfile.fullName.trim().isNotEmpty &&
            !liveProfile.fullName.toLowerCase().contains('visitor'))
        ? liveProfile.fullName
        : (user != null &&
                user.fullName.trim().isNotEmpty &&
                !user.fullName.toLowerCase().contains('visitor'))
            ? user.fullName
            : loc.translate('student');

    // Real academic progress calculation moved to top profile header
    final totalLessons = coursesProv.courses.fold<int>(0, (sum, c) => sum + c.lessons.length);
    int completedLessons = 0;
    for (final c in coursesProv.courses) {
      for (final l in c.lessons) {
        if (coursesProv.isLessonCompleted(l.id)) {
          completedLessons++;
        }
      }
    }
    final overallProgress = totalLessons > 0 ? (completedLessons / totalLessons) : 0.0;
    final overallPercent = (overallProgress * 100).toInt();

    // 5 Destinations: 1. Fuula Ijo, 2. Koorsoota, 3. Deggersa, 4. Beeksisa, 5. Profaayilii
    final screens = [
      HomeDashboardScreen(
        guestOnly: isGuestView,
        onNavigateTab: (idx) => setState(() => _currentIndex = idx),
      ),
      CoursesListScreen(guestOnly: isGuestView),
      const DeggersaScreen(),
      BeeksisaScreen(guestOnly: isGuestView),
      const ProfileScreen(),
    ];

    return Directionality(
      textDirection: langProv.textDirection,
      child: Scaffold(
        backgroundColor: AppColors.backgroundLight,
        // Top App Bar / Welcome Header with integrated Real Progress Bar
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 22,
            ),
            tooltip: loc.translate('close'),
            onPressed: () {
              if (_currentIndex != 0) {
                setState(() => _currentIndex = 0);
              } else {
                _showExitConfirmation(context, loc);
              }
            },
          ),
          title: InkWell(
            onTap: () => setState(() => _currentIndex = 4), // Navigate to Profile
            borderRadius: BorderRadius.circular(20),
            child: Row(
              children: [
                // Profile Avatar with refined gold ring
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.goldAccent,
                      width: 1.8,
                    ),
                  ),
                  child: ClipOval(
                    child: liveProfile?.profilePhotoUrl != null &&
                            liveProfile!.profilePhotoUrl!.isNotEmpty
                        ? Image.network(
                            liveProfile.profilePhotoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.person_rounded,
                              color: AppColors.goldAccent,
                              size: 22,
                            ),
                          )
                        : Icon(
                            PresetAvatars.getById(liveProfile?.avatarPreset).icon,
                            color: AppColors.goldAccent,
                            size: 22,
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                // Greeting, Student Name, and Progress Bar
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            loc.translate('welcomeGreeting'),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withOpacity(0.85),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.goldAccent.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.goldAccent.withOpacity(0.6),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              loc.translate('student'),
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.goldAccent,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 1),
                      Text(
                        studentName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                      // Integrated Real Learning Progress
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: overallProgress,
                                minHeight: 4,
                                backgroundColor: Colors.white.withOpacity(0.25),
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.goldAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '$overallPercent%',
                            style: const TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.goldAccent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: const [
            NotificationBellIcon(),
            SizedBox(width: 6),
          ],
        ),
        // Preserve navigation state and scroll positions of all 5 tabs
        body: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
        // Persistent High-Contrast Bottom Navigation Bar with docked MiniAudioPlayer
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniAudioPlayerBar(),
            Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0), width: 1.0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
            top: false,
            child: NavigationBarTheme(
              data: NavigationBarThemeData(
                indicatorColor: AppColors.statusApprovedBg, // #DDF5E6 soft green indicator
                labelTextStyle: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary, // #087A45 deep Islamic green
                    );
                  }
                  return const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569), // Neutral slate
                  );
                }),
                iconTheme: MaterialStateProperty.resolveWith((states) {
                  if (states.contains(MaterialState.selected)) {
                    return const IconThemeData(
                      color: AppColors.primary, // #087A45
                      size: 24,
                    );
                  }
                  return const IconThemeData(
                    color: Color(0xFF475569), // Neutral slate
                    size: 23,
                  );
                }),
              ),
              child: NavigationBar(
                selectedIndex: _currentIndex,
                backgroundColor: Colors.white,
                elevation: 0,
                height: 64,
                onDestinationSelected: (idx) =>
                    setState(() => _currentIndex = idx),
                destinations: [
                  // 1. Fuula Ijo (Home)
                  NavigationDestination(
                    icon: const Icon(Icons.home_outlined),
                    selectedIcon: const Icon(Icons.home_rounded),
                    label: loc.translate('home'),
                  ),
                  // 2. Koorsoota (Courses)
                  NavigationDestination(
                    icon: const Icon(Icons.menu_book_outlined),
                    selectedIcon: const Icon(Icons.menu_book_rounded),
                    label: loc.translate('courses'),
                  ),
                  // 3. Deggersa (Support)
                  NavigationDestination(
                    icon: const Icon(Icons.volunteer_activism_outlined),
                    selectedIcon: const Icon(Icons.volunteer_activism_rounded),
                    label: loc.translate('support'),
                  ),
                  // 4. Beeksisa (Announcements - with unread notification badge)
                  NavigationDestination(
                    icon: unreadCount > 0
                        ? Badge(
                            label: Text('$unreadCount'),
                            backgroundColor: AppColors.rubyRed,
                            child: const Icon(Icons.campaign_outlined),
                          )
                        : const Icon(Icons.campaign_outlined),
                    selectedIcon: unreadCount > 0
                        ? Badge(
                            label: Text('$unreadCount'),
                            backgroundColor: AppColors.rubyRed,
                            child: const Icon(Icons.campaign_rounded),
                          )
                        : const Icon(Icons.campaign_rounded),
                    label: loc.translate('announcements'),
                  ),
                  // 5. Profaayilii (Profile)
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline_rounded),
                    selectedIcon: const Icon(Icons.person_rounded),
                    label: loc.translate('profile'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  ),
);
  }
}
