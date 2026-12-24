import 'dart:ui';

import 'package:flutter/material.dart';

import '../../domain/demo_seats.dart';
import '../../domain/seat.dart';
import '../../domain/venue.dart';
import '../theme.dart';

const _wonColor = Color(0xFF8FBF7F);
const _lostColor = Color(0xFFD9645A);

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
    final held = <Offset>[];
    for (final s in venue?.seats.values ?? const <Seat>[]) {
      final point = Offset(s.x, s.y);
      if (s.status == SeatStatus.held) {
        held.add(point);
        continue;
      }
      final color = switch (s.status) {
        SeatStatus.available => tierColors[s.tier]!,
        SeatStatus.sold => s.id == demoBoughtSeat ? _lostColor : soldColor,
        _ => surface,
      };
      groups.putIfAbsent(color, () => []).add(point);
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

    final halo = Paint()..color = amber.withValues(alpha: .25);
    final ring = Paint()
      ..color = amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final hand = Paint()
      ..color = ivory
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (final c in held) {
      canvas.drawCircle(c, 5, halo);
      canvas.drawCircle(c, 4.2, ring);
      // small clock hands mean "waiting"
      canvas.drawLine(c, c + const Offset(0, -2.4), hand);
      canvas.drawLine(c, c + const Offset(1.8, 0), hand);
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
      final fill = s.id == demoReleasedSeat ? _wonColor : ivory;
      canvas.drawCircle(c, r, Paint()..color = fill);
      canvas.drawCircle(c, r * .4, Paint()..color = bg);
    }
  }

  @override
  bool shouldRepaint(SelectionPainter old) => true;
}

class WaitingPainter extends CustomPainter {
  WaitingPainter(this.seats, this.pulse) : super(repaint: pulse);

  final List<Seat> seats;
  final Animation<double> pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ivory.withValues(alpha: 1 - pulse.value)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final s in seats) {
      canvas.drawCircle(Offset(s.x, s.y), 5 + 5 * pulse.value, paint);
    }
  }

  @override
  bool shouldRepaint(WaitingPainter old) => true;
}
