import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/queue_rules.dart';
import '../domain/seat.dart';
import '../domain/selection_rules.dart';
import 'venue_controller.dart';

class Booking {
  const Booking({
    this.selected = const {},
    this.waiting = const {},
    this.won,
    this.lost,
  });

  final Set<String> selected;
  final Set<String> waiting;
  final String? won;
  final String? lost;
}

final bookingProvider = NotifierProvider<BookingController, Booking>(
  BookingController.new,
);

class BookingController extends Notifier<Booking> {
  @override
  Booking build() {
    ref.listen(venueProvider, (_, next) {
      final venue = next.value;
      if (venue == null) return;
      final out = resolveBooking(state.selected, state.waiting, venue.seats);
      if (out.won == null && out.lost == null) return;
      _update(
        Booking(
          selected: out.selected,
          waiting: out.waiting,
          won: out.won,
          lost: out.lost,
        ),
      );
    });
    return const Booking();
  }

  void _update(Booking next) {
    state = next;
    ref.read(venueProvider.notifier).protected = next.selected;
  }

  SelectionResult toggle(String id) {
    final venue = ref.read(venueProvider).value!;
    final seat = venue.seats[id]!;
    final free = venue.maxSeats - state.waiting.length;

    if (seat.status == SeatStatus.held) {
      if (state.waiting.contains(id)) {
        _update(
          Booking(
            selected: state.selected,
            waiting: {...state.waiting}..remove(id),
          ),
        );
        return SelectionResult.left;
      }
      if (state.selected.length >= free) return SelectionResult.limitReached;
      _update(
        Booking(selected: state.selected, waiting: {...state.waiting, id}),
      );
      return SelectionResult.queued;
    }

    final out = toggleSeat(state.selected, seat, maxSeats: free);
    _update(Booking(selected: out.selected, waiting: state.waiting));
    return out.result;
  }

  void confirm() {
    final ids = state.selected;
    // keep the queue; clear the selection first so our sale is not a conflict
    _update(Booking(waiting: state.waiting));
    for (final id in ids) {
      ref.read(venueProvider.notifier).sell(id);
    }
  }
}
