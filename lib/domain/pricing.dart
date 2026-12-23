import 'seat.dart';

int totalPrice(Iterable<Seat> seats, Map<PriceTier, int> prices) =>
    seats.fold(0, (sum, seat) => sum + prices[seat.tier]!);
