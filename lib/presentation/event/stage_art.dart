import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

class StageArt extends StatefulWidget {
  const StageArt({super.key});

  @override
  State<StageArt> createState() => _StageArtState();
}

class _StageArtState extends State<StageArt>
    with SingleTickerProviderStateMixin {
  late final _sway = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: _StagePainter(
        CurvedAnimation(parent: _sway, curve: Curves.easeInOut),
      ),
      size: Size.infinite,
    ),
  );
}

class _StagePainter extends CustomPainter {
  _StagePainter(this.sway) : super(repaint: sway);

  final Animation<double> sway;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final floor = h * .86;
    final top = Offset(w / 2, 8);
    final shift = (sway.value - .5) * w * .12;

    void beam(double spread, double alpha, double move) {
      final path = Path()
        ..moveTo(top.dx, top.dy)
        ..lineTo(w / 2 - w * spread + move, floor)
        ..lineTo(w / 2 + w * spread + move, floor)
        ..close();
      canvas.drawPath(path, Paint()..color = amber.withValues(alpha: alpha));
    }

    beam(.42, .12, shift);
    beam(.22, .20, -shift);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, floor),
        width: w * .9,
        height: h * .14,
      ),
      Paint()..color = amber,
    );
    canvas.drawCircle(top, min(w, h) * .035, Paint()..color = ivory);

    final ink = Paint()
      ..color = bg
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    final head = Offset(w / 2, floor - h * .34);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: head, width: 24, height: 40),
        const Radius.circular(12),
      ),
      ink,
    );
    canvas.drawLine(head + const Offset(0, 26), Offset(w / 2, floor), ink);
    canvas.drawLine(Offset(w / 2 - 18, floor), Offset(w / 2 + 18, floor), ink);
  }

  @override
  bool shouldRepaint(_StagePainter old) => false;
}
