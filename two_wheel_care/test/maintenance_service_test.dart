import 'package:flutter_test/flutter_test.dart';

import 'package:two_wheel_care/model/vehicle.dart';
import 'package:two_wheel_care/model/maintenance_schedule.dart';
import 'package:two_wheel_care/service/maintenance_service.dart';

void main() {
  group('MaintenanceService Tests', () {
    late Vehicle vehicle;
    late MaintenanceService service;
    late MaintenanceSchedule schedule;

    setUp(() {
      vehicle = Vehicle(
        vehicleName: 'Honda Click',
        vehicleType: VehicleType.motorcycle,
        odometerKilometers: 15000,
      );

      service = MaintenanceService();

      schedule = MaintenanceSchedule(
        taskName: 'Engine Oil',
        intervalKilometers: 5000,
        lastMaintenanceOdometer: 10000,
      );
    });

    test('Add a valid maintenance task', () {
      service.addMaintenanceTask(vehicle: vehicle, schedule: schedule);

      expect(vehicle.maintenanceSchedules.length, 1);
    });

    test('Reject an invalid maintenance interval', () {
      final invalidSchedule = MaintenanceSchedule(
        taskName: 'Engine Oil',
        intervalKilometers: -100,
        lastMaintenanceOdometer: 10000,
      );

      expect(
        () => service.addMaintenanceTask(
          vehicle: vehicle,
          schedule: invalidSchedule,
        ),
        throwsArgumentError,
      );
    });

    test('Calculate next maintenance distance', () {
      expect(service.calculateNextMaintenance(schedule), 15000);
    });

    test('Detect overdue maintenance', () {
      vehicle.odometerKilometers = 17500;

      final status = service.getMaintenanceStatus(
        vehicle: vehicle,
        schedule: schedule,
      );

      expect(status, MaintenanceStatus.overdue);
    });

    test('Detect maintenance exactly due', () {
      final status = service.getMaintenanceStatus(
        vehicle: vehicle,
        schedule: schedule,
      );

      expect(status, MaintenanceStatus.due);
    });

    test('Delete an existing maintenance task', () {
      service.addMaintenanceTask(vehicle: vehicle, schedule: schedule);

      service.deleteMaintenanceTask(vehicle: vehicle, schedule: schedule);

      expect(vehicle.maintenanceSchedules, isEmpty);
    });

    test('Show health message when fewer than five tasks are registered', () {
      expect(
        service.getVehicleHealthMessage(vehicle),
        MaintenanceService.insufficientTasksHealthMessage,
      );
      expect(service.getVehicleHealthPercentage(vehicle), isNull);

      for (var i = 0; i < 4; i++) {
        service.addMaintenanceTask(
          vehicle: vehicle,
          schedule: MaintenanceSchedule(
            taskName: 'Task $i',
            lastMaintenanceOdometer: 10000,
          ),
        );
      }

      expect(
        service.getVehicleHealthMessage(vehicle),
        MaintenanceService.insufficientTasksHealthMessage,
      );
      expect(service.getVehicleHealthPercentage(vehicle), isNull);
    });

    test('Do not show health message with five tasks', () {
      for (var i = 0; i < 5; i++) {
        service.addMaintenanceTask(
          vehicle: vehicle,
          schedule: MaintenanceSchedule(
            taskName: 'Task $i',
            lastMaintenanceOdometer: 10000,
          ),
        );
      }
      expect(service.getVehicleHealthMessage(vehicle), isNull);
    });

    test('Calculate health percentage from maintenance task statuses', () {
      final schedules = [
        MaintenanceSchedule(
          taskName: 'Upcoming',
          intervalKilometers: 6000,
          lastMaintenanceOdometer: 10000,
        ),
        MaintenanceSchedule(
          taskName: 'Due soon',
          intervalKilometers: 5100,
          lastMaintenanceOdometer: 10000,
        ),
        MaintenanceSchedule(
          taskName: 'Due',
          intervalKilometers: 5000,
          lastMaintenanceOdometer: 10000,
        ),
        MaintenanceSchedule(
          taskName: 'Overdue',
          intervalKilometers: 4900,
          lastMaintenanceOdometer: 10000,
        ),
        MaintenanceSchedule(
          taskName: 'Upcoming too',
          intervalKilometers: 7000,
          lastMaintenanceOdometer: 10000,
        ),
      ];

      for (final item in schedules) {
        service.addMaintenanceTask(vehicle: vehicle, schedule: item);
      }

      expect(service.getVehicleHealthPercentage(vehicle), 65);
    });
  });
}
