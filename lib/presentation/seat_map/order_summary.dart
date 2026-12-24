import 'package:flutter/material.dart';

import '../../domain/pricing.dart';
import '../../domain/seat.dart';
import '../theme.dart';

String seatLabel(Seat s) => '${s.section}, row ${s.row}, seat ${s.number}';

class OrderSummary extends StatelessWidget {
  const OrderSummary({
    super.key,
    required this.seats,
    required this.prices,
    required this.maxSeats,
    required this.buttonLabel,
    required this.onPressed,
    this.showList = true,
  });

  final List<Seat> seats;
  final Map<PriceTier, int> prices;
  final int maxSeats;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool showList;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: showList ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showList)
              Expanded(
                child: ListView(children: [
                  for (final s in seats)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(seatLabel(s)),
                      subtitle: Text(s.tier.name),
                      trailing: Text(taka(prices[s.tier] ?? 0)),
                    ),
                ]),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${seats.length} of $maxSeats seats',
                    style: const TextStyle(color: muted)),
                Text(taka(totalPrice(seats, prices)),
                    style: Theme.of(context).textTheme.headlineSmall),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: seats.isEmpty ? null : onPressed,
              child: Text(buttonLabel),
            ),
          ],
        ),
      );
}