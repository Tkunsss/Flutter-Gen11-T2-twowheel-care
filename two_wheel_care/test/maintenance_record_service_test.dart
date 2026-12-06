
import 'package:flutter_test/flutter_test.dart';

import 'package:two_wheel_care/model/vehicle.dart';
import 'package:two_wheel_care/model/maintenance_schedule.dart';
import 'package:two_wheel_care/service/maintenance_record_service.dart';

void main() {
  group('MaintenanceRecordService Tests', () {
    late Vehicle vehicle;
    late MaintenanceSchedule schedule;
    late MaintenanceRecordService service;

    setUp(() {
      vehicle = Vehicle(
        vehicleName: 'Honda Click',
        vehicleType: VehicleType.motorcycle,
        odometerKilometers: 15000,
      );

      schedule = MaintenanceSchedule(
        taskName: 'Engine Oil',
        intervalKilometers: 5000,
        lastMaintenanceOdometer: 10000,
      );

      vehicle.maintenanceSchedules.add(schedule);
      service = MaintenanceRecordService();
    });

    test('Record completed maintenance', () {
      final record = service.completeMaintenance(
        vehicle: vehicle,
        schedule: schedule,
        odometerKilometers: 15000,
        maintenanceDate: DateTime.now(),
      );

      expect(record.taskName, 'Engine Oil');
      expect(vehicle.maintenanceRecords.length, 1);
      expect(schedule.lastMaintenanceOdometer, 15000);
    });

    test('Reject maintenance for an unknown task', () {
      final unknownSchedule = MaintenanceSchedule(
        taskName: 'Brake Oil',
        intervalKilometers: 5000,
        lastMaintenanceOdometer: 10000,
      );

      expect(
        () => service.completeMaintenance(
          vehicle: vehicle,
          schedule: unknownSchedule,
          odometerKilometers: 15000,
          maintenanceDate: DateTime.now(),
        ),
        throwsStateError,
      );
    });

    test('Reject maintenance odometer above current reading', () {
      expect(
        () => service.completeMaintenance(
          vehicle: vehicle,
          schedule: schedule,
          odometerKilometers: 16000,
          maintenanceDate: DateTime.now(),
        ),
        throwsArgumentError,
      );
    });

    test('Retrieve maintenance history', () {
      service.completeMaintenance(
        vehicle: vehicle,
        schedule: schedule,
        odometerKilometers: 15000,
        maintenanceDate: DateTime.now(),
      );

      final history = service.getMaintenanceHistory(vehicle);

      expect(history.length, 1);
      expect(history.first.taskName, 'Engine Oil');
    });
  });
}
