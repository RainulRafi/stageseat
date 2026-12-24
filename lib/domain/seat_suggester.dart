import 'seat.dart';
import 'venue.dart';

/// Closest free seat, preferring the same price tier and section.
Seat? suggestSeat(Venue venue, Seat lost, Set<String> taken) {
  Seat? best;
  var bestScore = double.infinity;
  for (final s in venue.seats.values) {
    if (s.status != SeatStatus.available || taken.contains(s.id)) continue;
    if (s.accessible && !lost.accessible) continue;
    final dx = s.x - lost.x, dy = s.y - lost.y;
    var score = dx * dx + dy * dy;
    if (s.tier != lost.tier) score += 100000;
    if (s.section != lost.section) score += 10000;
    if (score < bestScore) {
      best = s;
      bestScore = score;
    }
  }
  return best;
}
