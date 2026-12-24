import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/seat_suggester.dart';
import '../../state/booking_controller.dart';
import '../../state/venue_controller.dart';
import '../theme.dart';
import 'order_summary.dart';

Future<void> showConflictSheet(BuildContext context, String lostId) =>
    showModalBottomSheet(
      context: context,
      builder: (_) => ConflictSheet(lostId: lostId),
    );

class ConflictSheet extends ConsumerWidget {
  const ConflictSheet({super.key, required this.lostId});

  final String lostId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venue = ref.watch(venueProvider).value!;
    final taken = ref.watch(bookingProvider).selected;
    final lost = venue.seats[lostId]!;
    final next = suggestSeat(venue, lost, taken);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${seatLabel(lost)} was just sold',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              next == null
                  ? 'No other seat is free right now.'
                  : 'Closest free seat: ${seatLabel(next)}, ${taka(venue.prices[next.tier]!)}',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 16),
            if (next != null)
              FilledButton(
                onPressed: () {
                  ref.read(bookingProvider.notifier).toggle(next.id);
                  Navigator.pop(context);
                },
                child: const Text('Take this seat'),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Choose myself'),
            ),
          ],
        ),
      ),
    );
  }
}
