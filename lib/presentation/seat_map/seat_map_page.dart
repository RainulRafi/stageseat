import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/seat.dart';
import '../../state/booking_controller.dart';
import '../../state/venue_controller.dart';
import '../checkout/checkout_page.dart';
import '../theme.dart';
import 'conflict_sheet.dart';
import 'order_summary.dart';
import 'seat_map_view.dart';

class SeatMapPage extends ConsumerWidget {
  const SeatMapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(venueProvider);
    final venue = async.value;
    final booking = ref.watch(bookingProvider);
    final seats = [for (final id in booking.selected) venue!.seats[id]!];
    final wide = MediaQuery.sizeOf(context).width >= 700;

    ref.listen(bookingProvider.select((b) => b.lost), (_, lost) {
      if (lost != null) showConflictSheet(context, lost);
    });

    final map = Column(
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
                    CircleAvatar(radius: 5, backgroundColor: tierColors[tier]),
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
        Expanded(
          child: async.hasError
              ? const Center(child: Text('Could not load the seat map'))
              : const SeatMapView(),
        ),
      ],
    );

    final summary = OrderSummary(
      seats: seats,
      prices: venue?.prices ?? const {},
      maxSeats: venue?.maxSeats ?? 6,
      buttonLabel: 'Review order',
      showList: wide,
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CheckoutPage()),
      ),
    );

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
        child: wide
            ? Row(
                children: [
                  Expanded(child: map),
                  ColoredBox(
                    color: surface,
                    child: SizedBox(width: 320, child: summary),
                  ),
                ],
              )
            : Column(
                children: [
                  Expanded(child: map),
                  summary,
                ],
              ),
      ),
    );
  }
}
