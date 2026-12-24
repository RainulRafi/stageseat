import 'dart:ui';

import 'package:flutter/material.dart';

import '../../domain/seat.dart';
import '../../domain/venue.dart';
import '../theme.dart';

class SeatPainter extends CustomPainter {
  SeatPainter(this.venue);

  final Venue? venue;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRRect(
      RRect.fromLTRBR(400, 20, 800, 90, const Radius.circular(24)),
      Paint()..color = amber,
    );
    final label = TextPainter(
      text: const TextSpan(
        text: 'Stage',
        style: TextStyle(color: bg, fontSize: 26),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, Offset(600 - label.width / 2, 55 - label.height / 2));

    final groups = <Color, List<Offset>>{};
    for (final s in venue?.seats.values ?? const <Seat>[]) {
      final color = switch (s.status) {
        SeatStatus.available => tierColors[s.tier]!,
        SeatStatus.sold => soldColor,
        SeatStatus.blocked => surface,
      };
      groups.putIfAbsent(color, () => []).add(Offset(s.x, s.y));
    }
    for (final e in groups.entries) {
      canvas.drawPoints(
        PointMode.points,
        e.value,
        Paint()
          ..color = e.key
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(SeatPainter old) => old.venue != venue;
}

class SelectionPainter extends CustomPainter {
  SelectionPainter(this.seats, this.newest, this.pop);

  final List<Seat> seats;
  final String? newest;
  final double pop;

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in seats) {
      final r = s.id == newest ? 5 * pop : 5.0;
      final c = Offset(s.x, s.y);
      canvas.drawCircle(c, r, Paint()..color = ivory);
      canvas.drawCircle(c, r * .4, Paint()..color = bg);
    }
  }

  @override
  bool shouldRepaint(SelectionPainter old) => true;
}
