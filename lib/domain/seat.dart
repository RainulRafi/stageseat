enum SeatStatus { available, held, sold, blocked }

enum PriceTier { platinum, gold, silver, bronze }

class Seat {
  const Seat({
    required this.id,
    required this.section,
    required this.row,
    required this.number,
    required this.x,
    required this.y,
    required this.tier,
    required this.status,
    this.accessible = false,
  });

  factory Seat.fromJson(Map<String, dynamic> json) => Seat(
    id: json['id'] as String,
    section: json['section'] as String,
    row: json['row'] as int,
    number: json['number'] as int,
    x: (json['x'] as num).toDouble(),
    y: (json['y'] as num).toDouble(),
    tier: PriceTier.values.byName(json['tier'] as String),
    status: SeatStatus.values.byName(json['status'] as String),
    accessible: json['accessible'] == true,
  );

  final String id;
  final String section;
  final int row;
  final int number;
  final double x;
  final double y;
  final PriceTier tier;
  final SeatStatus status;
  final bool accessible;

  Seat copyWith({SeatStatus? status}) => Seat(
    id: id,
    section: section,
    row: row,
    number: number,
    x: x,
    y: y,
    tier: tier,
    status: status ?? this.status,
    accessible: accessible,
  );
}
