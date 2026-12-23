import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/seat.dart';
import 'package:stageseat/domain/selection_rules.dart';

Seat seat(String id, [SeatStatus status = SeatStatus.available]) => Seat(
  id: id,
  section: 'A',
  row: 1,
  number: 1,
  x: 0,
  y: 0,
  tier: PriceTier.gold,
  status: status,
);

void main() {
  test('adds then removes a seat', () {
    final first = toggleSeat({}, seat('a'), maxSeats: 6);
    expect(first.result, SelectionResult.added);

    final second = toggleSeat(first.selected, seat('a'), maxSeats: 6);
    expect(second.selected, isEmpty);
  });

  test('refuses a seventh seat', () {
    final six = {'1', '2', '3', '4', '5', '6'};
    final out = toggleSeat(six, seat('7'), maxSeats: 6);
    expect(out.result, SelectionResult.limitReached);
    expect(out.selected, six);
  });

  test('refuses a sold seat', () {
    final out = toggleSeat({}, seat('a', SeatStatus.sold), maxSeats: 6);
    expect(out.result, SelectionResult.unavailable);
  });
}
