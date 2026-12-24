import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pricing.dart';
import '../../domain/seat.dart';
import '../../state/booking_controller.dart';
import '../../state/venue_controller.dart';
import '../theme.dart';
import 'seat_map_view.dart';

class SeatMapPage extends ConsumerWidget {
  const SeatMapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venue = ref.watch(venueProvider).value;
    final booking = ref.watch(bookingProvider);
    final seats = [for (final id in booking.selected) venue!.seats[id]!];

    ref.listen(bookingProvider.select((b) => b.lost), (_, lost) {
      if (lost == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('One of your seats was just sold')),
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose seats'),
        actions: [
          // demo helper for the recording
          IconButton(
            tooltip: 'Demo: sell one of my seats',
            icon: const Icon(Icons.bolt),
            onPressed: booking.selected.isEmpty
                ? null
                : () => ref
                      .read(venueProvider.notifier)
                      .sell(booking.selected.first),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final tier in PriceTier.values)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 5,
                          backgroundColor: tierColors[tier],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          venue == null
                              ? tier.name
                              : '${tier.name} ${taka(venue.prices[tier]!)}',
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const Expanded(child: SeatMapView()),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${seats.length} of ${venue?.maxSeats ?? 6} seats',
                        style: const TextStyle(color: muted),
                      ),
                      Text(
                        taka(
                          venue == null ? 0 : totalPrice(seats, venue.prices),
                        ),
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: null, // checkout: next step
                    child: const Text('Review order'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
