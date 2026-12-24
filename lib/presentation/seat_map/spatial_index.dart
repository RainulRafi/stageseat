import 'dart:math';
import 'dart:ui';

import '../../domain/seat.dart';

class SpatialIndex {
  SpatialIndex(Iterable<Seat> seats) {
    for (final s in seats) {
      _cells.putIfAbsent(_key(s.x ~/ _size, s.y ~/ _size), () => []).add(s);
    }
  }

  static const _size = 20;
  final _cells = <int, List<Seat>>{};

  int _key(int cx, int cy) => cx * 1000 + cy;

  String? nearest(Offset p, {double radius = 7}) {
    String? best;
    var bestDistance = radius;
    final cx = p.dx ~/ _size, cy = p.dy ~/ _size;
    for (var i = cx - 1; i <= cx + 1; i++) {
      for (var j = cy - 1; j <= cy + 1; j++) {
        for (final s in _cells[_key(i, j)] ?? const <Seat>[]) {
          final d = sqrt(pow(s.x - p.dx, 2) + pow(s.y - p.dy, 2));
          if (d <= bestDistance) {
            best = s.id;
            bestDistance = d;
          }
        }
      }
    }
    return best;
  }
}
