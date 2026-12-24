import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/venue_loader.dart';
import '../domain/demo_seats.dart';
import '../domain/seat.dart';
import '../domain/venue.dart';

final venueProvider = AsyncNotifierProvider<VenueController, Venue>(
  VenueController.new,
);

class VenueController extends AsyncNotifier<Venue> {
  static const holdDuration = Duration(seconds: 10);
  static const _demoSeats = [demoReleasedSeat, demoBoughtSeat];

  final _random = Random();
  final _available = <String>[];
  final _holds = <String, Timer>{};
  final holdEnds = <String, DateTime>{};
  Timer? _saleTimer;

  @override
  Future<Venue> build() async {
    ref.onDispose(() {
      _saleTimer?.cancel();
      for (final t in _holds.values) {
        t.cancel();
      }
    });
    final venue = await loadVenue();
    _available
      ..clear()
      ..addAll(
        venue.seats.values
            .where(
              (s) =>
                  s.status == SeatStatus.available &&
                  !_demoSeats.contains(s.id),
            )
            .map((s) => s.id),
      );
    _scheduleSale();
    return Venue(
      seats: {
        ...venue.seats,
        for (final id in _demoSeats)
          id: venue.seats[id]!.copyWith(status: SeatStatus.held),
      },
      prices: venue.prices,
      maxSeats: venue.maxSeats,
    );
  }

  void _scheduleSale() {
    _saleTimer = Timer(
      Duration(milliseconds: 2000 + _random.nextInt(2001)),
      () {
        if (_available.isNotEmpty) {
          sell(_available[_random.nextInt(_available.length)]);
        }
        _scheduleSale();
      },
    );
  }

  void sell(String id) {
    if (!_available.remove(id)) return;
    _setStatus(id, SeatStatus.sold);
  }

  /// A demo hold counts down only while the user is waiting for that seat.
  void syncQueue(Set<String> waiting) {
    for (final id in _demoSeats) {
      final held = state.value?.seats[id]?.status == SeatStatus.held;
      if (waiting.contains(id) && held && !_holds.containsKey(id)) {
        holdEnds[id] = DateTime.now().add(holdDuration);
        _holds[id] = Timer(holdDuration, () => _endHold(id));
      } else if (!waiting.contains(id)) {
        _holds.remove(id)?.cancel();
        holdEnds.remove(id);
      }
    }
  }

  void _endHold(String id) {
    _holds.remove(id);
    holdEnds.remove(id);
    final released = id == demoReleasedSeat;
    if (released) _available.add(id);
    _setStatus(id, released ? SeatStatus.available : SeatStatus.sold);
  }

  void _setStatus(String id, SeatStatus status) {
    final venue = state.value!;
    state = AsyncData(
      Venue(
        seats: {
          ...venue.seats,
          id: venue.seats[id]!.copyWith(status: status),
        },
        prices: venue.prices,
        maxSeats: venue.maxSeats,
      ),
    );
  }
}
