import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/pricing.dart';
import '../../state/booking_controller.dart';
import '../../state/venue_controller.dart';
import '../seat_map/order_summary.dart';
import 'ticket_view.dart';

class CheckoutPage extends ConsumerWidget {
  const CheckoutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venue = ref.watch(venueProvider).value!;
    final seats = [
      for (final id in ref.watch(bookingProvider).selected) venue.seats[id]!,
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Your order')),
      body: SafeArea(
        child: OrderSummary(
          seats: seats,
          prices: venue.prices,
          maxSeats: venue.maxSeats,
          buttonLabel: 'Confirm booking',
          onPressed: () {
            final ticket = TicketView(
              id: 'SS-${DateTime.now().millisecondsSinceEpoch}',
              seats: seats,
              total: totalPrice(seats, venue.prices),
            );
            ref.read(bookingProvider.notifier).confirm();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => ticket),
            );
          },
        ),
      ),
    );
  }
}
