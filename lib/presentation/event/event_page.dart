import 'package:flutter/material.dart';

import '../seat_map/seat_map_page.dart';
import '../theme.dart';
import 'stage_art.dart';

class EventPage extends StatelessWidget {
  const EventPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, 24 * (1 - t)),
                    child: child,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: (constraints.maxHeight * .5).clamp(200.0, 420.0),
                      child: const StageArt(),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Echoes of Dhaka Live',
                      style: TextStyle(
                        fontSize: 40,
                        height: 1.1,
                        fontWeight: FontWeight.w600,
                        fontVariations: [FontVariation('wght', 600)],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Bashundhara Arena\n'
                      'Friday 12 February 2027, 7:00 pm\n'
                      'Seats from ৳1,500',
                      style: TextStyle(color: muted, height: 1.7, fontSize: 16),
                    ),
                    const SizedBox(height: 32),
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
      ),
    ),
  );
}
