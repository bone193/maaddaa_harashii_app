import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maaddaa_harashii_app/core/theme/app_theme.dart';
import 'package:maaddaa_harashii_app/features/splash/splash_screen.dart';

void main() {
  testWidgets('splash fits common phone sizes in light and dark themes', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetPhysicalSize);

    const sizes = [Size(320, 568), Size(360, 800), Size(412, 915)];
    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      for (final size in sizes) {
        tester.view.physicalSize = size;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            home: const SplashScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(tester.takeException(), isNull);
        expect(find.text('Itti Fufi...'), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            RegExp('Sheekh Adam Tuula.*Sheekh Dawid Mohammed Shune'),
          ),
          findsOneWidget,
        );

        final loadingText = tester.widget<Text>(find.text('Itti Fufi...'));
        expect(
          loadingText.style?.color,
          themeMode == ThemeMode.dark
              ? Colors.white
              : AppTheme.lightTheme.colorScheme.onSurface,
        );

        final posterRect = tester.getRect(find.byType(Image));
        expect(posterRect.left, greaterThanOrEqualTo(0));
        expect(posterRect.right, lessThanOrEqualTo(size.width));

        final progressRect = tester.getRect(
          find.byType(LinearProgressIndicator),
        );
        final loadingTextRect = tester.getRect(find.text('Itti Fufi...'));
        expect(progressRect.bottom, lessThan(size.height - 24));
        expect(loadingTextRect.bottom, lessThan(size.height - 24));
      }
    }
  });
}
