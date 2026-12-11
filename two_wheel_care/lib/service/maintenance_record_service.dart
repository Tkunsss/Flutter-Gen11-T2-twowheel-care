// Records completed maintenance and retrieves a vehicle's maintenance history.
import '../model/vehicle.dart';
import '../model/maintenance_schedule.dart';
import '../model/odometer_record.dart';
import 'odometer_service.dart';

class MaintenanceRecordService {
  final OdometerService _odometerService;
  int _nextRecordId = 1;

  MaintenanceRecordService({OdometerService? odometerService})
    : _odometerService = odometerService ?? OdometerService();

  // Records a completed task and updates its schedule with the date and reading. schedule must belong to vehicle, and the supplied date and odometer
  OdometerRecord completeMaintenance({
    required Vehicle vehicle,
    required Motorcycle motorcycle,
    required MaintenanceSchedule schedule,
    required int odometerKilometers,
    required DateTime maintenanceDate,
    bool rollover = false,
    int? maximumReading,
  }) {
    // Checks whether the maintenance task belongs to this vehicle.
    if (!vehicle.motorcycles.contains(motorcycle) ||
        !motorcycle.maintenanceSchedules.contains(schedule)) {
      throw StateError('Maintenance task does not exist.');
    }

    // Prevents recording a maintenance date in the future.
    if (maintenanceDate.isAfter(DateTime.now())) {
      throw ArgumentError('Maintenance date cannot be in the future.');
    }

    // check the last maintenance date. Prevents the maintenance date from being earlier than the previous record.
    if (schedule.lastMaintenanceDate != null &&
        maintenanceDate.isBefore(schedule.lastMaintenanceDate!)) {
      throw ArgumentError('Maintenance date cannot go backwards.');
    }

    if (odometerKilometers < motorcycle.currentOdometer.odometerKilometers) {
      if (!rollover || maximumReading == null) {
        throw ArgumentError('Invalid maintenance odometer.');
      }
    }

    if (odometerKilometers != motorcycle.currentOdometer.odometerKilometers) {
      _odometerService.updateOdometer(
        motorcycle,
        odometerKilometers,
        rollover: rollover,
        maximumReading: maximumReading,
        recordedDate: maintenanceDate,
      );
    }

    final current = motorcycle.currentOdometer;

    // Creates a record for the completed maintenance task.
    final record = OdometerRecord(
      id: _nextRecordId++,
      odometerKilometers: current.odometerKilometers,
      totalKilometers: current.totalKilometers,
      recordedDate: maintenanceDate,
    );

    // Adds the record to this maintenance task's history.
    schedule.maintenanceRecords.add(record);

    // The latest odometer and date come from the newest maintenance record.
    schedule.status = MaintenanceTaskStatus.completed;
    return record;
  }

  // Returns one maintenance task's history as a read-only list.
  List<OdometerRecord> getMaintenanceHistory(MaintenanceSchedule schedule) {
    return List.unmodifiable(schedule.maintenanceRecords);
  }
}
