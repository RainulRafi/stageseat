import 'package:flutter/material.dart';

import 'presentation/event/event_page.dart';
import 'presentation/theme.dart';

class StageSeatApp extends StatelessWidget {
  const StageSeatApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'StageSeat',
    debugShowCheckedModeBanner: false,
    theme: appTheme,
    home: const EventPage(),
  );
}
