import 'package:flutter/material.dart';

class EventPage extends StatelessWidget {
  const EventPage({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B1D72), Color(0xFF0E0B16)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    const Icon(Icons.music_note_rounded, size: 72),
                    const SizedBox(height: 24),
                    Text('Echoes of Dhaka Live', style: text.displaySmall),
                    const SizedBox(height: 12),
                    Text('Bashundhara Arena', style: text.titleLarge),
                    Text('Fri, 12 Feb 2027 · 7:00 PM', style: text.bodyLarge),
                    const SizedBox(height: 8),
                    Text('Tickets from ৳1,500', style: text.bodyMedium),
                    const Spacer(),
                    FilledButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Seat map coming next')),
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text('Choose seats'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
