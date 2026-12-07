import 'fuel_calculation.dart';

class Trip {
  const Trip({this.id, this.vehicleId, required this.fuelType, required this.price,
    required this.expense, required this.distance, this.startOdometer, this.endOdometer,
    required this.createdAt, this.note = ''});
  final int? id;
  final int? vehicleId;
  final FuelType fuelType;
  final double price, expense, distance;
  final double? startOdometer, endOdometer;
  final DateTime createdAt;
  final String note;
  double get quantity => expense / price;
  double get mileage => distance / quantity;
  double get costPerKm => expense / distance;

  Map<String, Object?> toMap() => {'id': id, 'vehicle_id': vehicleId, 'fuel': fuelType.name,
    'price': price, 'expense': expense, 'distance': distance,
    'start_odometer': startOdometer, 'end_odometer': endOdometer,
    'created_at': createdAt.toIso8601String(), 'note': note};

  factory Trip.fromMap(Map<String, Object?> map) => Trip(id: map['id'] as int?,
    vehicleId: map['vehicle_id'] as int?,
    fuelType: FuelType.values.firstWhere((f) => f.name == map['fuel'], orElse: () => FuelType.petrol),
    price: (map['price'] as num).toDouble(), expense: (map['expense'] as num).toDouble(),
    distance: (map['distance'] as num).toDouble(),
    startOdometer: (map['start_odometer'] as num?)?.toDouble(),
    endOdometer: (map['end_odometer'] as num?)?.toDouble(),
    createdAt: DateTime.parse(map['created_at'] as String),
    note: map['note'] as String? ?? '');
}

