// Records completed maintenance and retrieves a vehicle's maintenance history.
import '../model/vehicle.dart';
import '../model/maintenance_schedule.dart';
import '../model/maintenance_record.dart';

class MaintenanceRecordService {
  // Records a completed task and updates its schedule with the date and reading. schedule must belong to vehicle, and the supplied date and odometer
  MaintenanceRecord completeMaintenance({
    required Vehicle vehicle,
    required MaintenanceSchedule schedule,
    required int odometerKilometers,
    required DateTime maintenanceDate,
  }) {
    // Checks whether the maintenance task belongs to this vehicle.
    if (!vehicle.maintenanceSchedules.contains(schedule)) {
      throw StateError('Maintenance task does not exist.');
    }
    
    // Checks whether the maintenance odometer is within a valid range.
    if (odometerKilometers < schedule.lastMaintenanceOdometer ||
        odometerKilometers > vehicle.odometerKilometers) {
      throw ArgumentError('Invalid maintenance odometer.');
    }
    // 40,000km ≤ odometer ≤ 52,500 km
    // example schedule.lastMaintenanceOdometer = 40,000 km vehicle.odometerKilometers = 52,500 km
    
    // Prevents recording a maintenance date in the future.
    if (maintenanceDate.isAfter(DateTime.now())) {
      throw ArgumentError('Maintenance date cannot be in the future.');
    }

    // Prevents the maintenance date from being earlier than the previous record.
    if (schedule.lastMaintenanceDate != null &&
        maintenanceDate.isBefore(schedule.lastMaintenanceDate!)) {
      throw ArgumentError('Maintenance date cannot go backwards.');
    }

    // Creates a record for the completed maintenance task.
    final record = MaintenanceRecord(
      taskName: schedule.taskName,
      odometerKilometers: odometerKilometers,
      maintenanceDate: maintenanceDate,
    );

    // Adds the new record to the vehicle's maintenance history.
    vehicle.maintenanceRecords.add(record);

    // Updates the schedule with the latest maintenance information.
    schedule.lastMaintenanceOdometer = odometerKilometers;
    schedule.lastMaintenanceDate = maintenanceDate;
    return record;
  }

  // Returns the vehicle's maintenance history as a read-only list.
  List<MaintenanceRecord> getMaintenanceHistory(Vehicle vehicle) {
    return List.unmodifiable(vehicle.maintenanceRecords);
  }
}
