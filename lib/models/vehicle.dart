import 'fuel_calculation.dart';

class Vehicle {
  const Vehicle({this.id, required this.name, this.registration = '',
    this.type = 'Car', this.preferredFuel = FuelType.petrol});
  final int? id;
  final String name;
  final String registration;
  final String type;
  final FuelType preferredFuel;

  Map<String, Object?> toMap() => {'id': id, 'name': name, 'registration': registration,
    'type': type, 'fuel': preferredFuel.name};

  factory Vehicle.fromMap(Map<String, Object?> map) => Vehicle(
    id: map['id'] as int?, name: map['name'] as String,
    registration: map['registration'] as String? ?? '', type: map['type'] as String? ?? 'Car',
    preferredFuel: FuelType.values.firstWhere((f) => f.name == map['fuel'], orElse: () => FuelType.petrol));
}

