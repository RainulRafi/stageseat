import 'package:flutter/material.dart';

import '../seat_map/seat_map_page.dart';
import '../theme.dart';

class EventPage extends StatelessWidget {
  const EventPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(
                  child: Icon(Icons.mic_external_on, size: 140, color: amber),
                ),
                Text(
                  'Echoes of Dhaka Live',
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Bashundhara Arena\nFriday 12 February 2027, 7:00 pm\nSeats from ৳1,500',
                  style: TextStyle(color: muted, height: 1.7, fontSize: 16),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SeatMapPage()),
                  ),
                  child: const Text('Choose seats'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
