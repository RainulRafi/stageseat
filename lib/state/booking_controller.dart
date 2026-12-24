import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/seat.dart';
import '../domain/selection_rules.dart';
import 'venue_controller.dart';

class Booking {
  const Booking({this.selected = const {}, this.lost});

  final Set<String> selected;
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
      for (final id in state.selected) {
        if (venue.seats[id]!.status == SeatStatus.sold) {
          state = Booking(selected: {...state.selected}..remove(id), lost: id);
          break;
        }
      }
    });
    return const Booking();
  }

  SelectionResult toggle(String id) {
    final venue = ref.read(venueProvider).value!;
    final out = toggleSeat(
      state.selected,
      venue.seats[id]!,
      maxSeats: venue.maxSeats,
    );
    state = Booking(selected: out.selected);
    return out.result;
  }
}
