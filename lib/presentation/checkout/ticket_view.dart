import 'package:flutter/material.dart';

import '../../domain/seat.dart';
import '../seat_map/order_summary.dart';
import '../theme.dart';

class TicketView extends StatelessWidget {
  const TicketView({
    super.key,
    required this.id,
    required this.seats,
    required this.total,
  });

  final String id;
  final List<Seat> seats;
  final int total;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Seats booked')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 420),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: ivory,
              borderRadius: BorderRadius.circular(20),
            ),
            child: DefaultTextStyle(
              style: const TextStyle(color: bg, fontSize: 16, height: 1.6),
              child: Column(
                children: [
                  const Text(
                    'Echoes of Dhaka Live',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    'Bashundhara Arena\n12 February 2027, 7:00 pm',
                    textAlign: TextAlign.center,
                  ),
                  const Divider(color: muted, height: 32),
                  for (final s in seats) Text(seatLabel(s)),
                  const SizedBox(height: 12),
                  Text('Total ${taka(total)}'),
                  const Icon(Icons.qr_code_2, size: 112, color: bg),
                  Text(id),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
