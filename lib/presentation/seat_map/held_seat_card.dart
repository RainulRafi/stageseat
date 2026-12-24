import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/seat.dart';
import '../../domain/selection_rules.dart';
import '../../state/booking_controller.dart';
import '../../state/venue_controller.dart';
import '../theme.dart';
import 'order_summary.dart';

Future<void> showHeldSeatCard(BuildContext context, String seatId) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: surface,
      builder: (_) => HeldSeatCard(seatId: seatId),
    );

class HeldSeatCard extends ConsumerStatefulWidget {
  const HeldSeatCard({super.key, required this.seatId});

  final String seatId;

  @override
  ConsumerState<HeldSeatCard> createState() => _HeldSeatCardState();
}

class _HeldSeatCardState extends ConsumerState<HeldSeatCard> {
  bool _closing = false;
  bool _full = false;

  /// Closes only this card, even if another sheet is on top of it.
  void _close() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null) Navigator.of(context).removeRoute(route);
    });
  }

  @override
  Widget build(BuildContext context) {
    final venue = ref.watch(venueProvider).value!;
    final waiting = ref.watch(
      bookingProvider.select((b) => b.waiting.contains(widget.seatId)),
    );
    final seat = venue.seats[widget.seatId]!;
    if (seat.status != SeatStatus.held) _close();

    final text = Theme.of(context).textTheme;
    final total = VenueController.holdDuration.inMilliseconds;
    final end = ref.read(venueProvider.notifier).holdEnds[widget.seatId];
    final left = end?.difference(DateTime.now()) ?? Duration.zero;
    final safeLeft = left.isNegative ? Duration.zero : left;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SizedBox.square(
                  dimension: 72,
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey(end),
                    tween: Tween(
                      begin: end == null ? 1 : safeLeft.inMilliseconds / total,
                      end: end == null ? 1 : 0,
                    ),
                    duration: safeLeft,
                    builder: (_, value, _) => Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: value,
                          strokeWidth: 5,
                          strokeCap: StrokeCap.round,
                          color: amber,
                          backgroundColor: soldColor,
                        ),
                        Center(
                          child: Text(
                            end == null
                                ? 'Held'
                                : '${(value * total / 1000).ceil()}s',
                            style: text.titleMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        waiting ? 'You are next in line' : 'Seat on hold',
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        seatLabel(seat),
                        style: const TextStyle(color: muted),
                      ),
                      Text(
                        '${seat.tier.name}, ${taka(venue.prices[seat.tier]!)}',
                        style: TextStyle(color: tierColors[seat.tier]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Someone else has selected this seat but has not bought it yet. '
              'You can wait in line or choose another seat.',
              style: TextStyle(color: muted, height: 1.5),
            ),
            const SizedBox(height: 16),
            const _Term(
              icon: Icons.check_circle_outline,
              title: 'If they let it go',
              body:
                  'The seat is added to your selection automatically. '
                  'It is booked only after you confirm.',
            ),
            const _Term(
              icon: Icons.event_busy_outlined,
              title: 'If they buy it',
              body:
                  'You leave the line, pay nothing, and we suggest '
                  'the closest free seat.',
            ),
            if (_full)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'You already have ${venue.maxSeats} seats. Remove one first.',
                  style: const TextStyle(color: amber),
                ),
              ),
            FilledButton(
              onPressed: () {
                final result = ref
                    .read(bookingProvider.notifier)
                    .toggle(widget.seatId);
                setState(() => _full = result == SelectionResult.limitReached);
              },
              child: Text(waiting ? 'Leave the line' : 'Wait in line'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(waiting ? 'Keep waiting' : 'Choose another seat'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Term extends StatelessWidget {
  const _Term({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: amber),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(body, style: const TextStyle(color: muted, height: 1.4)),
            ],
          ),
        ),
      ],
    ),
  );
}
