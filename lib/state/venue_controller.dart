import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/venue_loader.dart';
import '../domain/seat.dart';
import '../domain/venue.dart';

final venueProvider = AsyncNotifierProvider<VenueController, Venue>(
  VenueController.new,
);

class VenueController extends AsyncNotifier<Venue> {
  final _random = Random();
  final _available = <String>[];
  Timer? _timer;

  @override
  Future<Venue> build() async {
    ref.onDispose(() => _timer?.cancel());
    final venue = await loadVenue();
    _available
      ..clear()
      ..addAll(
        venue.seats.values
            .where((s) => s.status == SeatStatus.available)
            .map((s) => s.id),
      );
    _schedule();
    return venue;
  }

  void _schedule() {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: 2000 + _random.nextInt(2001)), () {
      _sellRandom();
      _schedule();
    });
  }

  void _sellRandom() {
    if (_available.isEmpty) return;
    sell(_available[_random.nextInt(_available.length)]);
  }

  void sell(String id) {
    final venue = state.value;
    final index = _available.indexOf(id);
    if (venue == null || index < 0) return;

    // swap-remove
    _available[index] = _available.last;
    _available.removeLast();

    state = AsyncData(
      Venue(
        seats: {
          ...venue.seats,
          id: venue.seats[id]!.copyWith(status: SeatStatus.sold),
        },
        prices: venue.prices,
        maxSeats: venue.maxSeats,
      ),
    );
  }
}
