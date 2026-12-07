enum FuelType { cng, petrol, diesel, electric, lpgKg, lpgLitre, other }

extension FuelTypeInfo on FuelType {
  String get label => switch (this) {
        FuelType.cng => 'CNG',
        FuelType.petrol => 'Petrol',
        FuelType.diesel => 'Diesel',
        FuelType.electric => 'Electric',
        FuelType.lpgKg => 'LPG (kg)',
        FuelType.lpgLitre => 'LPG (litre)',
        FuelType.other => 'Other',
      };

  String get unit => switch (this) {
        FuelType.cng || FuelType.lpgKg => 'kg',
        FuelType.electric => 'kWh',
        FuelType.lpgLitre || FuelType.petrol || FuelType.diesel => 'litre',
        FuelType.other => 'unit',
      };
}

class FuelCalculation {
  const FuelCalculation({
    required this.fuelType,
    required this.pricePerUnit,
    required this.expense,
    required this.distanceKm,
  });

  final FuelType fuelType;
  final double pricePerUnit;
  final double expense;
  final double distanceKm;

  double get quantity => expense / pricePerUnit;
  double get mileage => distanceKm / quantity;
  double get costPerKm => expense / distanceKm;
  double get distancePer100 => 100 / costPerKm;

  static double? odometerDistance(double startKm, double endKm) {
    if (!startKm.isFinite || !endKm.isFinite || startKm < 0 || endKm <= startKm) return null;
    return endKm - startKm;
  }

  double requiredFuel(double plannedDistanceKm) {
    if (!plannedDistanceKm.isFinite || plannedDistanceKm < 0) {
      throw ArgumentError.value(plannedDistanceKm, 'plannedDistanceKm');
    }
    return plannedDistanceKm / mileage;
  }

  double tripCost(double plannedDistanceKm) => requiredFuel(plannedDistanceKm) * pricePerUnit;

  static FuelCalculation? tryCreate({
    required FuelType fuelType,
    required double pricePerUnit,
    required double expense,
    required double distanceKm,
  }) {
    if (![pricePerUnit, expense, distanceKm].every((v) => v.isFinite && v > 0)) return null;
    return FuelCalculation(fuelType: fuelType, pricePerUnit: pricePerUnit,
        expense: expense, distanceKm: distanceKm);
  }
}

