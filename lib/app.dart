import 'package:flutter/material.dart';

import 'presentation/event/event_page.dart';

class StageSeatApp extends StatelessWidget {
  const StageSeatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StageSeat',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C4DFF),
          brightness: Brightness.dark,
        ),
      ),
      home: const EventPage(),
    );
  }
}
