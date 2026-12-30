import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Original MealConnect logo combining a food plate, spoon,
/// and community people silhouettes in brand green, orange, and cream.
class MealConnectLogo extends StatelessWidget {
  final double size;
  final bool showContainer;

  const MealConnectLogo({
    super.key,
    this.size = 40,
    this.showContainer = true,
  });

  @override
  Widget build(BuildContext context) {
    final logoPaint = CustomPaint(
      size: Size.square(showContainer ? size * 0.72 : size),
      painter: _MealConnectLogoPainter(),
    );

    if (!showContainer) return logoPaint;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryGreen,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: AppShadows.subtle,
      ),
      alignment: Alignment.center,
      child: logoPaint,
    );
  }
}

class _MealConnectLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final creamPaint = Paint()
      ..color = AppColors.creamBackground
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final greenPaint = Paint()
      ..color = AppColors.primaryGreen
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final orangePaint = Paint()
      ..color = AppColors.accentOrange
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final orangeStroke = Paint()
      ..color = AppColors.warmOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..isAntiAlias = true;

    // 1. Food plate (outer cream circle + warm orange inner rim)
    final plateCenter = Offset(w * 0.5, h * 0.58);
    final plateRadius = w * 0.34;
    canvas.drawCircle(plateCenter, plateRadius, creamPaint);
    canvas.drawCircle(plateCenter, plateRadius * 0.76, orangeStroke);

    // 2. Spoon resting diagonally/vertically inside the plate
    final spoonBowl = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.49),
      width: w * 0.14,
      height: h * 0.2,
    );
    canvas.drawOval(spoonBowl, greenPaint);
    final spoonHandle = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.7),
        width: w * 0.05,
        height: h * 0.24,
      ),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(spoonHandle, greenPaint);

    // 3. Community people (three heads & shoulders arching over the plate)
    // Left person (cream head, orange shoulders)
    canvas.drawCircle(Offset(w * 0.24, h * 0.27), w * 0.075, creamPaint);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.24, h * 0.41),
        width: w * 0.2,
        height: h * 0.18,
      ),
      3.14,
      3.14,
      true,
      orangePaint,
    );

    // Right person (cream head, orange shoulders)
    canvas.drawCircle(Offset(w * 0.76, h * 0.27), w * 0.075, creamPaint);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.76, h * 0.41),
        width: w * 0.2,
        height: h * 0.18,
      ),
      3.14,
      3.14,
      true,
      orangePaint,
    );

    // Center person (elevated, cream head, orange shoulders)
    canvas.drawCircle(Offset(w * 0.5, h * 0.16), w * 0.088, creamPaint);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.31),
        width: w * 0.24,
        height: h * 0.2,
      ),
      3.14,
      3.14,
      true,
      orangePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
