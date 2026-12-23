import 'seat.dart';

class Venue {
  const Venue({
    required this.seats,
    required this.prices,
    required this.maxSeats,
  });

  final Map<String, Seat> seats;
  final Map<PriceTier, int> prices;
  final int maxSeats;
}
