import 'package:flutter_test/flutter_test.dart';

import 'package:two_wheel_care/model/maintenance_schedule.dart';
import 'package:two_wheel_care/service/maintenance_record_service.dart';
import 'package:two_wheel_care/service/maintenance_service.dart';
import 'package:two_wheel_care/service/odometer_service.dart';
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
        model: 'Honda',
        odometerKilometers: 15000,
        notes: 'Daily vehicle',
      );

      expect(vehicle.motorcycleName, 'Honda Click');
      expect(vehicle.id, 1);
      expect(vehicle.model, 'Honda');
      expect(vehicle.currentOdometer.odometerKilometers, 15000);
      expect(vehicle.notes, 'Daily vehicle');
      expect(service.getVehicle().motorcycles, contains(vehicle));
    });

    test('Reject an empty vehicle name', () {
      expect(
        () =>
            service.registerVehicle(vehicleName: '', odometerKilometers: 15000),
        throwsArgumentError,
      );
    });

    test('Reject a negative odometer', () {
      expect(
        () => service.registerVehicle(
          vehicleName: 'Honda Click',
          odometerKilometers: -1,
        ),
        throwsArgumentError,
      );
    });

    test('Register multiple motorcycles in one vehicle', () {
      final first = service.registerVehicle(
        vehicleName: 'Honda Click',
        odometerKilometers: 15000,
      );

      final second = service.registerVehicle(
        vehicleName: 'Honda XR',
        odometerKilometers: 20000,
      );

      expect(service.getVehicle().motorcycles, [first, second]);
      expect(first.id, 1);
      expect(second.id, 2);
    });

    test('Reject getting a vehicle before registration', () {
      expect(() => service.getVehicle(), throwsStateError);
    });

    test('Update vehicle information', () {
      final vehicle = service.registerVehicle(
        vehicleName: 'Honda XR 230',
        odometerKilometers: 15000,
      );

      service.updateVehicleInfo(
        motorcycle: vehicle,
        vehicleName: 'Honda XT 250',
        model: 'Honda',
        notes: 'Updated notes',
      );

      expect(vehicle.motorcycleName, 'Honda XT 250');
      expect(vehicle.model, 'Honda');
      expect(vehicle.notes, 'Updated notes');
    });

    test('Reject updating a vehicle not owned by the service', () {
      final otherVehicle = service.registerVehicle(
        vehicleName: 'Honda Click',
        odometerKilometers: 15000,
      );
      final secondService = VehicleService();

      expect(
        () => secondService.updateVehicleInfo(
          motorcycle: otherVehicle,
          vehicleName: 'Honda XR',
        ),
        throwsArgumentError,
      );
    });

    test('Reject an empty updated vehicle name', () {
      final vehicle = service.registerVehicle(
        vehicleName: 'Honda Click',
        odometerKilometers: 15000,
      );

      expect(
        () =>
            service.updateVehicleInfo(motorcycle: vehicle, vehicleName: '   '),
        throwsArgumentError,
      );
    });

    test('Update and restore the motorcycle odometer', () {
      final motorcycle = service.registerVehicle(
        vehicleName: 'Honda Click',
        odometerKilometers: 10000,
      );
      final odometerService = OdometerService();

      odometerService.updateOdometer(motorcycle, 10500);
      expect(motorcycle.currentOdometer.odometerKilometers, 10500);
      expect(motorcycle.currentOdometer.totalKilometers, 10500);
      expect(odometerService.getOdometerHistory(motorcycle).length, 2);
      expect(
        service
            .getVehicle()
            .motorcycles
            .first
            .currentOdometer
            .odometerKilometers,
        10500,
      );

      odometerService.undoLastUpdate(motorcycle);
      expect(motorcycle.currentOdometer.odometerKilometers, 10000);
      expect(motorcycle.currentOdometer.totalKilometers, 10000);
      expect(odometerService.getOdometerHistory(motorcycle).length, 1);
      expect(odometerService.canUndo(motorcycle), isFalse);
    });

    test('Track accumulated distance after odometer rollover', () {
      final motorcycle = service.registerVehicle(
        vehicleName: 'Honda Click',
        odometerKilometers: 9998,
      );
      final odometerService = OdometerService();

      final record = odometerService.updateOdometer(
        motorcycle,
        3,
        rollover: true,
        maximumReading: 9999,
      );

      expect(record.odometerKilometers, 3);
      expect(record.totalKilometers, 10003);
      expect(motorcycle.totalKilometers, 10003);
    });

    test('Create and complete a maintenance task', () {
      final motorcycle = service.registerVehicle(
        vehicleName: 'Honda Click',
        odometerKilometers: 15000,
      );
      final vehicle = service.getVehicle();
      final maintenanceService = MaintenanceService();
      final schedule = maintenanceService.addMaintenanceTask(
        motorcycle: motorcycle,
        taskName: 'Engine Oil',
        intervalKilometers: 5000,
      );

      expect(schedule.status, MaintenanceTaskStatus.upcoming);
      expect(schedule.startingOdometer, 15000);
      expect(schedule.startingTotalKilometers, 15000);
      expect(maintenanceService.calculateNextMaintenance(schedule), 20000);

      schedule.status = MaintenanceTaskStatus.inProgress;
      expect(schedule.status, MaintenanceTaskStatus.inProgress);

      final record = MaintenanceRecordService().completeMaintenance(
        vehicle: vehicle,
        motorcycle: motorcycle,
        schedule: schedule,
        odometerKilometers: 16000,
        maintenanceDate: DateTime(2026, 12, 10),
      );

      expect(motorcycle.currentOdometer.odometerKilometers, 16000);
      expect(motorcycle.currentOdometer.totalKilometers, 16000);
      expect(record.odometerKilometers, 16000);
      expect(record.totalKilometers, 16000);
      expect(schedule.status, MaintenanceTaskStatus.completed);
      expect(schedule.maintenanceRecords, contains(record));
    });
  });
}
