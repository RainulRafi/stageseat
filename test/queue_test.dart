import 'package:flutter_test/flutter_test.dart';
import 'package:stageseat/domain/queue_rules.dart';
import 'package:stageseat/domain/seat.dart';

Map<String, Seat> seats(SeatStatus status) => {
  'a': Seat(
    id: 'a',
    section: 'A',
    row: 1,
    number: 1,
    x: 0,
    y: 0,
    tier: PriceTier.gold,
    status: status,
  ),
};

void main() {
  test('released hold moves to selection', () {
    final out = resolveBooking({}, {'a'}, seats(SeatStatus.available));
    expect(out.selected, {'a'});
    expect(out.waiting, isEmpty);
  });

  test('bought hold is reported as lost', () {
    final out = resolveBooking({}, {'a'}, seats(SeatStatus.sold));
    expect(out.lost, 'a');
    expect(out.selected, isEmpty);
  });
}
