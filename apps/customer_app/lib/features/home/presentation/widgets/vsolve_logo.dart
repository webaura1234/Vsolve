// feature: home | layer: presentation

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Stylized yellow/purple "V" mark from the V SOLVE HUB mockup.
class VSolveLogo extends StatelessWidget {
  const VSolveLogo({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _VSolveLogoPainter(),
      ),
    );
  }
}

class _VSolveLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final purple = Paint()
      ..color = AppColors.primaryLight
      ..style = PaintingStyle.fill;

    final gold = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    final leftLeg = Path()
      ..moveTo(w * 0.18, h * 0.12)
      ..lineTo(w * 0.48, h * 0.88)
      ..lineTo(w * 0.58, h * 0.88)
      ..lineTo(w * 0.32, h * 0.12)
      ..close();

    final rightLeg = Path()
      ..moveTo(w * 0.82, h * 0.12)
      ..lineTo(w * 0.52, h * 0.88)
      ..lineTo(w * 0.62, h * 0.88)
      ..lineTo(w * 0.88, h * 0.12)
      ..close();

    canvas.drawPath(leftLeg, purple);
    canvas.drawPath(rightLeg, gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
