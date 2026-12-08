import 'package:flutter_test/flutter_test.dart';

import 'package:two_wheel_care/model/vehicle.dart';
import 'package:two_wheel_care/service/odometer_service.dart';

void main() {
  group('OdometerService Tests', () {
    late Vehicle vehicle;
    late OdometerService service;

    setUp(() {
      vehicle = Vehicle(
        vehicleName: 'Honda Click',
        vehicleType: VehicleType.motorcycle,
        odometerKilometers: 10000,
      );

      service = OdometerService();
    });

    test('Update odometer successfully', () {
      service.updateOdometer(vehicle, 10500);

      expect(vehicle.odometerKilometers, 10500);
    });

    test('Undo the most recent odometer update', () {
      service.updateOdometer(vehicle, 10500);

      service.undoLastUpdate(vehicle);

      expect(vehicle.odometerKilometers, 10000);
      expect(() => service.undoLastUpdate(vehicle), throwsStateError);
    });

    test('Reject negative odometer', () {
      expect(() => service.updateOdometer(vehicle, -100), throwsArgumentError);
    });

    test('Reject lower reading without rollover', () {
      expect(() => service.updateOdometer(vehicle, 100), throwsArgumentError);
    });

    test('Update odometer successfully after rollover', () {
      vehicle.odometerKilometers = 99999;

      service.updateOdometer(vehicle, 1, rollover: true, maximumReading: 99999);

      expect(vehicle.odometerKilometers, 1);
    });

    test('Reject rollover reading above maximum', () {
      vehicle.odometerKilometers = 99999;

      expect(
        () => service.updateOdometer(
          vehicle,
          100000,
          rollover: true,
          maximumReading: 99999,
        ),
        throwsArgumentError,
      );
    });

    test('Reject invalid rollover metadata for an unchanged reading', () {
      expect(
        () => service.updateOdometer(
          vehicle,
          vehicle.odometerKilometers,
          rollover: true,
          maximumReading: 0,
        ),
        throwsArgumentError,
      );
    });

    test('Calculate normal distance', () {
      final distance = service.calculateDistance(
        previousReading: 10000,
        currentReading: 10500,
      );

      expect(distance, 500);
    });

    test('Calculate distance after rollover', () {
      final distance = service.calculateDistance(
        previousReading: 99999,
        currentReading: 00001,
        maximumReading: 99999,
      );

      expect(distance, 2);
    });
  });
}
