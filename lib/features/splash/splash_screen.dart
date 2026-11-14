import 'dart:async';

import 'package:flutter/material.dart';

import '../auth/presentation/language_selection_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _posterAspectRatio = 682 / 900;
  static const _posterDescription =
      'MAADDAA HARAASHII SHEEKH ADAM TUULA. Barnoota Amantii Islaamaa. '
      'Sheekh Adam Tuula, Hundeessaa fi Barataa. '
      'Sheekh Dawid Mohammed Shune, Barataa fi Barsiisaa. '
      'Barnoonni ifa, dhaloonni bara baraan itti deebisa.';

  late final AnimationController _animController;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..forward();

    _timer = Timer(const Duration(milliseconds: 2800), _navigateToNext);
  }

  @override
  void dispose() {
    _animController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _navigateToNext() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, anim, secAnim) =>
            const LanguageSelectionScreen(),
        transitionsBuilder: (context, anim, secAnim, child) {
          return FadeTransition(opacity: anim, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final loadingTextColor = theme.brightness == Brightness.dark
        ? Colors.white
        : colors.onSurface;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _navigateToNext,
        child: SafeArea(
          minimum: const EdgeInsets.symmetric(horizontal: 12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: AspectRatio(
                        aspectRatio: _posterAspectRatio,
                        // The source poster includes a static loading footer.
                        // This top-aligned crop keeps all branding and both
                        // scholars visible while leaving room for a live loader.
                        child: Image.asset(
                          'assets/images/splash_poster.jpg',
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          semanticLabel: _posterDescription,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildPosterFallback(colors);
                          },
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 7,
                          child: AnimatedBuilder(
                            animation: _animController,
                            builder: (context, child) {
                              return LinearProgressIndicator(
                                value: _animController.value,
                                color: colors.primary,
                                backgroundColor: colors.primary.withValues(
                                  alpha: 0.16,
                                ),
                                semanticsLabel: 'Itti fufi',
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Itti Fufi...',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: loadingTextColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPosterFallback(ColorScheme colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_rounded, color: colors.onPrimary, size: 52),
              const SizedBox(height: 16),
              Text(
                'MAADDAA HARAASHII\nSHEEKH ADAM TUULA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.onPrimary,
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Barnoota Amantii Islaamaa',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
