import 'package:flutter_test/flutter_test.dart';
import 'package:fueltrack/models/fuel_calculation.dart';

void main() {
  test('calculates fuel quantity, mileage, running cost and ₹100 distance', () {
    final c = FuelCalculation.tryCreate(fuelType: FuelType.cng, pricePerUnit: 88, expense: 1993, distanceKm: 650)!;
    expect(c.quantity, closeTo(22.64772727, 1e-7));
    expect(c.mileage, closeTo(28.6874, 1e-3));
    expect(c.costPerKm, closeTo(3.0661538, 1e-6));
    expect(c.distancePer100, closeTo(32.6131, 1e-3));
  });
  test('uses electric unit in type and trip estimate', () {
    final c = FuelCalculation.tryCreate(fuelType: FuelType.electric, pricePerUnit: 8, expense: 400, distanceKm: 250)!;
    expect(c.fuelType.unit, 'kWh');
    expect(c.mileage, 5);
    expect(c.requiredFuel(100), 20);
    expect(c.tripCost(100), 160);
  });
  test('rejects non-positive, infinite, NaN and decimal invalid inputs', () {
    for (final values in [[0.0, 1.0, 1.0], [1.0, -2.0, 3.0], [double.infinity, 1.0, 1.0], [1.0, double.nan, 1.0]]) {
      expect(FuelCalculation.tryCreate(fuelType: FuelType.petrol, pricePerUnit: values[0], expense: values[1], distanceKm: values[2]), isNull);
    }
    expect(FuelCalculation.tryCreate(fuelType: FuelType.petrol, pricePerUnit: 90.5, expense: 100.25, distanceKm: 12.75), isNotNull);
  });
  test('uses the end odometer minus the start odometer as trip distance', () {
    expect(FuelCalculation.odometerDistance(12500, 13150.5), 650.5);
    expect(FuelCalculation.odometerDistance(13150.5, 12500), isNull);
    expect(FuelCalculation.odometerDistance(100, 100), isNull);
    expect(FuelCalculation.odometerDistance(-1, 100), isNull);
  });
}

