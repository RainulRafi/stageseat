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
  static const holdDuration = Duration(seconds: 15);

  final _random = Random();
  final _available = <String>[];
  final _holds = <String, Timer>{};
  final holdEnds = <String, DateTime>{};
  Timer? _saleTimer;
  Timer? _holdTimer;

  /// Seats the user has selected; other buyers cannot hold these.
  Set<String> protected = {};

  @override
  Future<Venue> build() async {
    ref.onDispose(() {
      _saleTimer?.cancel();
      _holdTimer?.cancel();
      for (final t in _holds.values) {
        t.cancel();
      }
    });
    final venue = await loadVenue();
    _available
      ..clear()
      ..addAll(
        venue.seats.values
            .where((s) => s.status == SeatStatus.available)
            .map((s) => s.id),
      );
    _scheduleSale();
    _holdTimer = Timer.periodic(const Duration(seconds: 3), (_) => _hold());
    return venue;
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

  void _hold() {
    if (state.value == null || _holds.length >= 6 || _available.isEmpty) return;
    final id = _available[_random.nextInt(_available.length)];
    if (protected.contains(id)) return;
    _available.remove(id);
    holdEnds[id] = DateTime.now().add(holdDuration);
    _holds[id] = Timer(holdDuration, () => _endHold(id));
    _setStatus(id, SeatStatus.held);
  }

  void _endHold(String id) {
    _holds.remove(id);
    holdEnds.remove(id);
    final bought = _random.nextBool();
    if (!bought) _available.add(id);
    _setStatus(id, bought ? SeatStatus.sold : SeatStatus.available);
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
