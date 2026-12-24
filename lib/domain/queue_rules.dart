import 'seat.dart';

({Set<String> selected, Set<String> waiting, String? won, String? lost})
resolveBooking(
  Set<String> selected,
  Set<String> waiting,
  Map<String, Seat> seats,
) {
  final nextSelected = {...selected};
  final nextWaiting = {...waiting};
  String? won, lost;

  for (final id in selected) {
    if (seats[id]!.status == SeatStatus.sold) {
      nextSelected.remove(id);
      lost = id;
    }
  }
  for (final id in waiting) {
    final status = seats[id]!.status;
    if (status == SeatStatus.held) continue;
    nextWaiting.remove(id);
    if (status == SeatStatus.available) {
      nextSelected.add(id);
      won = id;
    } else {
      lost = id;
    }
  }
  return (selected: nextSelected, waiting: nextWaiting, won: won, lost: lost);
}
