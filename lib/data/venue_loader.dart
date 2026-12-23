import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/seat.dart';
import '../domain/venue.dart';

Venue parseVenue(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  final seats = (json['seats'] as List).map(
    (s) => Seat.fromJson(s as Map<String, dynamic>),
  );
  final prices = json['price_by_tier_bdt'] as Map<String, dynamic>;

  return Venue(
    seats: {for (final seat in seats) seat.id: seat},
    prices: {
      for (final e in prices.entries)
        PriceTier.values.byName(e.key): e.value as int,
    },
    maxSeats: json['meta']['max_seats_per_order'] as int,
  );
}

Future<Venue> loadVenue() async {
  final source = await rootBundle.loadString('assets/stageseat-venue.json');
  return compute(parseVenue, source);
}
