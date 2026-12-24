import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/presentation/seat_map/order_summary.dart';

void main() {
  testWidgets('shows total and reacts to the button', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OrderSummary(
            seats: const [
              Seat(
                id: 'a',
                section: 'A',
                row: 1,
                number: 1,
                x: 0,
                y: 0,
                tier: PriceTier.gold,
                status: SeatStatus.available,
              ),
            ],
            prices: const {PriceTier.gold: 5000},
            maxSeats: 6,
            buttonLabel: 'Review order',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('1 of 6 seats'), findsOneWidget);
    expect(find.text('৳5,000'), findsNWidgets(2));
    await tester.tap(find.text('Review order'));
    expect(tapped, isTrue);
  });
}
