import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'mascot_controller.dart';

/// CustomPainter rendering "Labby" as a realistic, expressive human-like AI developer avatar.
class LabbyPainter extends CustomPainter {
  LabbyPainter({required this.mood});

  final MascotMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final auraColor = switch (mood) {
      MascotMood.idle => AppTheme.primaryAccent,
      MascotMood.guiding => AppTheme.secondaryAccent,
      MascotMood.compiling => AppTheme.warningColor,
      MascotMood.success => AppTheme.successColor,
      MascotMood.error => AppTheme.errorColor,
    };

    // Circular avatar backdrop with subtle mood ring
    canvas.drawCircle(
      Offset(cx, h / 2),
      w * 0.48,
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawCircle(
      Offset(cx, h / 2),
      w * 0.48,
      Paint()
        ..color = auraColor.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Clip avatar internals cleanly inside circle
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: Offset(cx, h / 2), radius: w * 0.46)),
    );

    // Shoulders / modern developer hoodie
    final hoodiePath = Path()
      ..moveTo(w * 0.12, h * 1.02)
      ..quadraticBezierTo(w * 0.22, h * 0.74, cx, h * 0.74)
      ..quadraticBezierTo(w * 0.78, h * 0.74, w * 0.88, h * 1.02)
      ..close();
    canvas.drawPath(hoodiePath, Paint()..color = const Color(0xFF1E293B));

    // Hoodie collar / V-neck detail
    final collarPath = Path()
      ..moveTo(w * 0.36, h * 0.76)
      ..lineTo(cx, h * 0.88)
      ..lineTo(w * 0.64, h * 0.76);
    canvas.drawPath(
      collarPath,
      Paint()
        ..color = auraColor.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Neck with subtle shadow
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.71),
          width: w * 0.18,
          height: h * 0.14,
        ),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFE0A98B),
    );

    // Back hair volume
    canvas.drawCircle(
      Offset(cx, h * 0.42),
      w * 0.26,
      Paint()..color = const Color(0xFF1E1B18),
    );

    // Ears
    final earPaint = Paint()..color = const Color(0xFFE8B598);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.27, h * 0.48),
        width: w * 0.08,
        height: h * 0.12,
      ),
      earPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.73, h * 0.48),
        width: w * 0.08,
        height: h * 0.12,
      ),
      earPaint,
    );

    // Human face oval with warm skin-tone gradient
    final faceRect = Rect.fromCenter(
      center: Offset(cx, h * 0.47),
      width: w * 0.44,
      height: h * 0.48,
    );
    final skinPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF5CBB1), Color(0xFFE5AE8E)],
      ).createShader(faceRect);
    canvas.drawOval(faceRect, skinPaint);

    // Subtle cheek warmth
    final blushPaint = Paint()
      ..color = const Color(0xFFF48FB1).withValues(alpha: 0.22);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.36, h * 0.54),
        width: w * 0.10,
        height: h * 0.05,
      ),
      blushPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.64, h * 0.54),
        width: w * 0.10,
        height: h * 0.05,
      ),
      blushPaint,
    );

    // Styled front hair sweep
    final hairPath = Path()
      ..moveTo(w * 0.26, h * 0.44)
      ..quadraticBezierTo(w * 0.28, h * 0.22, cx, h * 0.21)
      ..quadraticBezierTo(w * 0.73, h * 0.22, w * 0.74, h * 0.44)
      ..quadraticBezierTo(w * 0.63, h * 0.31, cx, h * 0.33)
      ..quadraticBezierTo(w * 0.37, h * 0.31, w * 0.26, h * 0.44)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = const Color(0xFF1E1B18));

    // Eyebrows
    final browPaint = Paint()
      ..color = const Color(0xFF2C221E)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final browOffsetL = mood == MascotMood.error ? 2.0 : -1.0;
    final browOffsetR = mood == MascotMood.guiding ? -2.5 : browOffsetL;
    canvas.drawLine(
      Offset(w * 0.35, h * 0.41 + browOffsetL),
      Offset(w * 0.44, h * 0.40),
      browPaint,
    );
    canvas.drawLine(
      Offset(w * 0.56, h * 0.40),
      Offset(w * 0.65, h * 0.41 + browOffsetR),
      browPaint,
    );

    // Human eyes (sclera + iris + pupil + catchlight)
    final leftEye = Offset(w * 0.40, h * 0.47);
    final rightEye = Offset(w * 0.60, h * 0.47);

    if (mood == MascotMood.success) {
      // Joyful squinting smile eyes
      final happyEye = Paint()
        ..color = const Color(0xFF1E1B18)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        Rect.fromCenter(center: leftEye, width: 9, height: 7),
        3.14,
        3.14,
        false,
        happyEye,
      );
      canvas.drawArc(
        Rect.fromCenter(center: rightEye, width: 9, height: 7),
        3.14,
        3.14,
        false,
        happyEye,
      );
    } else {
      for (final eye in [leftEye, rightEye]) {
        canvas.drawOval(
          Rect.fromCenter(center: eye, width: 9.5, height: 7.5),
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(eye, 3.1, Paint()..color = const Color(0xFF3E2723));
        canvas.drawCircle(eye, 1.7, Paint()..color = const Color(0xFF0F172A));
        canvas.drawCircle(
          eye + const Offset(-1.1, -1.1),
          0.9,
          Paint()..color = Colors.white,
        );
      }
    }

    // Subtle nose
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, h * 0.53), width: 4, height: 5),
      0.2,
      2.5,
      false,
      Paint()
        ..color = const Color(0xFFC98A6B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Expressive mouth per mood
    final mouthPaint = Paint()
      ..color = const Color(0xFF8D4E42)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    switch (mood) {
      case MascotMood.success:
      case MascotMood.guiding:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, h * 0.59),
            width: 14,
            height: 9,
          ),
          0.15,
          2.84,
          false,
          mouthPaint,
        );
      case MascotMood.error:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, h * 0.63),
            width: 12,
            height: 7,
          ),
          3.35,
          2.7,
          false,
          mouthPaint,
        );
      case MascotMood.compiling:
        canvas.drawCircle(
          Offset(cx, h * 0.61),
          2.6,
          Paint()..color = const Color(0xFF8D4E42),
        );
      case MascotMood.idle:
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(cx, h * 0.60),
            width: 11,
            height: 5,
          ),
          0.2,
          2.7,
          false,
          mouthPaint,
        );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LabbyPainter oldDelegate) =>
      oldDelegate.mood != mood;
}
