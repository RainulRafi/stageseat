import 'seat.dart';

enum SelectionResult { added, removed, limitReached, unavailable, queued, left }

({Set<String> selected, SelectionResult result}) toggleSeat(
  Set<String> selected,
  Seat seat, {
  required int maxSeats,
}) {
  if (selected.contains(seat.id)) {
    return (
      selected: {...selected}..remove(seat.id),
      result: SelectionResult.removed,
    );
  }
  if (seat.status != SeatStatus.available) {
    return (selected: selected, result: SelectionResult.unavailable);
  }
  if (selected.length >= maxSeats) {
    return (selected: selected, result: SelectionResult.limitReached);
  }
  return (selected: {...selected, seat.id}, result: SelectionResult.added);
}
