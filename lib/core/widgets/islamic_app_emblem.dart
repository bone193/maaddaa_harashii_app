import 'package:flutter/material.dart';

/// Islamic App Emblem for MAADDAA HARAASHII SHEEKH ADAM TUULA
/// Features:
/// - Dark Islamic Green background (#0D3823)
/// - Pure Gold outer ring / accent (#C5A059)
/// - Open Book (Kitaaba baname)
/// - Islamic Arch & Crescent Moon motif
class IslamicAppEmblem extends StatelessWidget {
  final double size;
  final double borderWidth;
  final Color primaryGreen;
  final Color goldColor;
  final bool showShadow;

  const IslamicAppEmblem({
    super.key,
    this.size = 80,
    this.borderWidth = 2.5,
    this.primaryGreen = const Color(0xFF0D3823),
    this.goldColor = const Color(0xFFC5A059),
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: primaryGreen,
        border: Border.all(
          color: goldColor,
          width: borderWidth,
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: primaryGreen.withValues(alpha: 0.25),
                  blurRadius: size * 0.16,
                  offset: Offset(0, size * 0.06),
                ),
                BoxShadow(
                  color: goldColor.withValues(alpha: 0.18),
                  blurRadius: size * 0.08,
                  offset: const Offset(0, 0),
                ),
              ]
            : null,
      ),
      child: ClipOval(
        child: CustomPaint(
          size: Size(size, size),
          painter: _IslamicEmblemPainter(
            goldColor: goldColor,
            primaryGreen: primaryGreen,
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(top: size * 0.12),
              child: Icon(
                Icons.menu_book_rounded,
                color: goldColor,
                size: size * 0.44,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IslamicEmblemPainter extends CustomPainter {
  final Color goldColor;
  final Color primaryGreen;

  _IslamicEmblemPainter({
    required this.goldColor,
    required this.primaryGreen,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Subtle inner concentric gold ring
    final innerRingPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius * 0.88, innerRingPaint);

    // 2. Islamic Arch (Mihrab / Qubba) arch outline at the top
    final archPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.022
      ..strokeCap = StrokeCap.round;

    final archPath = Path();
    final archWidth = size.width * 0.52;
    final archLeft = (size.width - archWidth) / 2;
    final archRight = archLeft + archWidth;
    final archBaseY = size.height * 0.56;
    final archPeakY = size.height * 0.16;

    archPath.moveTo(archLeft, archBaseY);
    archPath.lineTo(archLeft, archBaseY - size.height * 0.16);
    // Pointed Islamic arch cusp
    archPath.quadraticBezierTo(
      archLeft,
      archPeakY + size.height * 0.04,
      size.width / 2,
      archPeakY,
    );
    archPath.quadraticBezierTo(
      archRight,
      archPeakY + size.height * 0.04,
      archRight,
      archBaseY - size.height * 0.16,
    );
    archPath.lineTo(archRight, archBaseY);
    canvas.drawPath(archPath, archPaint);

    // 3. Mini Crescent Moon & Star at the Arch peak
    final crescentCenter = Offset(size.width / 2, archPeakY + size.height * 0.08);
    final crescentRadius = size.width * 0.055;

    final crescentPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.fill;

    // Draw crescent using path difference
    final outerCrescent = Path()
      ..addOval(Rect.fromCircle(center: crescentCenter, radius: crescentRadius));
    final innerCrescent = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(
          crescentCenter.dx + crescentRadius * 0.38,
          crescentCenter.dy - crescentRadius * 0.1,
        ),
        radius: crescentRadius * 0.82,
      ));

    final finalCrescent = Path.combine(
      PathOperation.difference,
      outerCrescent,
      innerCrescent,
    );
    canvas.drawPath(finalCrescent, crescentPaint);

    // Mini star dot near crescent
    final starPaint = Paint()
      ..color = goldColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(
        crescentCenter.dx + crescentRadius * 0.55,
        crescentCenter.dy - crescentRadius * 0.25,
      ),
      size.width * 0.012,
      starPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _IslamicEmblemPainter oldDelegate) {
    return oldDelegate.goldColor != goldColor ||
        oldDelegate.primaryGreen != primaryGreen;
  }
}
