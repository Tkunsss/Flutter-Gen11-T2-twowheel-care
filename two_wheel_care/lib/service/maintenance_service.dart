// Adds and removes maintenance tasks and calculates their due status.
import '../model/vehicle.dart';
import '../model/maintenance_schedule.dart';

enum MaintenanceStatus { upcoming, dueSoon, due, overdue }

class MaintenanceService {
  int _nextScheduleId = 1;

  static const int dueSoonKilometers = 200;

  // Adds schedule to vehicle after validating its task and odometer data.
  MaintenanceSchedule addMaintenanceTask({
    required Motorcycle motorcycle,
    required String taskName,
    int? intervalKilometers,
    DateTime? startingDate,
  }) {
    // Rejects a task name containing only whitespace.
    if (taskName.trim().isEmpty) {
      throw ArgumentError('Task name cannot be empty.');
    }

    // Requires a positive interval when a kilometer interval is provided.
    if (intervalKilometers != null && intervalKilometers <= 0) {
      throw ArgumentError('Invalid kilometer interval.');
    }

    final schedule = MaintenanceSchedule(
      id: _nextScheduleId++,
      taskName: taskName,
      intervalKilometers: intervalKilometers,
      startingOdometerRecord: motorcycle.currentOdometer,
      startingDate: startingDate,
    );

    motorcycle.maintenanceSchedules.add(schedule);
    return schedule;
  }

  // Removes schedule from vehicle, or throws if it is not attached.
  void deleteMaintenanceTask({
    required Motorcycle motorcycle,
    required MaintenanceSchedule schedule,
  }) {
    // Prevents deleting a task that is not attached to this vehicle.
    if (!motorcycle.maintenanceSchedules.contains(schedule)) {
      throw StateError('Maintenance task does not exist.');
    }

    motorcycle.maintenanceSchedules.remove(schedule);
  }

  // Returns the next service odometer from the last service reading and interval. Returns null when the schedule has no kilometer interval.
  int? calculateNextMaintenance(MaintenanceSchedule schedule) {
    // No interval means there is no next kilometer-based service reading.
    if (schedule.intervalKilometers == null) {
      return null;
    }

    return schedule.lastMaintenanceTotalKilometers +
        schedule.intervalKilometers!;
  }

  // Returns kilometers until the next service; a negative value means overdue. Returns null when the schedule has no kilometer interval.
  int? calculateRemainingKilometers({
    required Motorcycle motorcycle,
    required MaintenanceSchedule schedule,
  }) {
    final next = calculateNextMaintenance(schedule);
    // No next service reading means remaining distance cannot be calculated.
    if (next == null) return null;

    return next - motorcycle.totalKilometers;
  }

  // Classifies the task as upcoming, due soon, due, or overdue for vehicle.
  MaintenanceStatus getMaintenanceStatus({
    required Motorcycle motorcycle,
    required MaintenanceSchedule schedule,
  }) {
    final remaining = calculateRemainingKilometers(
      motorcycle: motorcycle,
      schedule: schedule,
    );

    // Without an interval, the task has no kilometer-based due status.
    if (remaining == null) {
      return MaintenanceStatus.upcoming;
    }
    // Zero remaining distance means the task is due now.
    if (remaining == 0) {
      return MaintenanceStatus.due;
    }
    // A negative distance means the vehicle has passed the next service point.
    if (remaining < 0) {
      return MaintenanceStatus.overdue;
    }
    // Marks the task due soon when it is within the configured threshold.
    if (remaining <= dueSoonKilometers) {
      return MaintenanceStatus.dueSoon;
    }

    return MaintenanceStatus.upcoming;
  }
}
