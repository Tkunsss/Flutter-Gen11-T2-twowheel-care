import 'odometer_record.dart';

enum MaintenanceTaskStatus { upcoming, inProgress, completed }

class MaintenanceSchedule {
  final int id;
  final String taskName;
  final int? intervalKilometers;

  // Physical odometer reading when this task was first added.
  final int startingOdometer;

  // distance at the time task was first added.
  final int startingTotalKilometers;

  final DateTime? startingDate;
  MaintenanceTaskStatus status;

  // Stores the odometer reading with each completed service.
  final List<OdometerRecord> maintenanceRecords = [];

  MaintenanceSchedule({
    required this.id,
    required this.taskName,
    this.intervalKilometers,
    required OdometerRecord startingOdometerRecord,
    this.startingDate,
    this.status = MaintenanceTaskStatus.upcoming,
  }) : startingOdometer = startingOdometerRecord.odometerKilometers,
       startingTotalKilometers = startingOdometerRecord.totalKilometers;

  int get lastMaintenanceOdometer {
    return maintenanceRecords.isEmpty
        ? startingOdometer
        : maintenanceRecords.last.odometerKilometers;
  }

  int get lastMaintenanceTotalKilometers {
    return maintenanceRecords.isEmpty
        ? startingTotalKilometers
        : maintenanceRecords.last.totalKilometers;
  }

  DateTime? get lastMaintenanceDate {
    return maintenanceRecords.isEmpty
        ? startingDate
        : maintenanceRecords.last.recordedDate;
  }
}
