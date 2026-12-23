import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/pricing.dart';
import 'package:stageseat/domain/seat.dart';

Seat seat(String id, PriceTier tier) => Seat(
  id: id,
  section: 'A',
  row: 1,
  number: 1,
  x: 0,
  y: 0,
  tier: tier,
  status: SeatStatus.available,
);

void main() {
  const prices = {PriceTier.gold: 5000, PriceTier.bronze: 1500};

  test('empty selection costs nothing', () {
    expect(totalPrice([], prices), 0);
  });

  test('adds prices across tiers', () {
    final seats = [seat('a', PriceTier.gold), seat('b', PriceTier.bronze)];
    expect(totalPrice(seats, prices), 6500);
  });
}
