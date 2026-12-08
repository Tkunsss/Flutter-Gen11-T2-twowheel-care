
import 'package:flutter_test/flutter_test.dart';

import 'package:two_wheel_care/model/vehicle.dart';
import 'package:two_wheel_care/service/vehicle_service.dart';

void main() {
  group('VehicleService Tests', () {
    late VehicleService service;

    setUp(() {
      service = VehicleService();
    });

    test('Register a valid vehicle', () {
      final vehicle = service.registerVehicle(
        vehicleName: 'Honda Click',
        vehicleType: VehicleType.motorcycle,
        odometerKilometers: 15000,
      );

      expect(vehicle.vehicleName, 'Honda Click');
      expect(service.getVehicle(), same(vehicle));
    });

    test('Reject an empty vehicle name', () {
      expect(
        () => service.registerVehicle(
          vehicleName: '',
          vehicleType: VehicleType.motorcycle,
          odometerKilometers: 15000,
        ),
        throwsArgumentError,
      );
    });

    test('Update vehicle information', () {
      final vehicle = service.registerVehicle(
        vehicleName: 'Honda XR 230',
        vehicleType: VehicleType.motorcycle,
        odometerKilometers: 15000,
      );

      service.updateVehicleInfo(
        vehicle: vehicle,
        vehicleName: 'Honda XT 250',
        vehicleType: VehicleType.bike,
      );

      expect(vehicle.vehicleName, 'Honda XT 250');
      expect(vehicle.vehicleType, VehicleType.bike);
    });
  });
}
