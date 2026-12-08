// Adds and removes maintenance tasks and calculates their due status.
import '../model/vehicle.dart';
import '../model/maintenance_schedule.dart';

enum MaintenanceStatus { upcoming, dueSoon, due, overdue }

class MaintenanceService {
  static const int dueSoonKilometers = 200;
  static const int minimumTasksForVehicleHealth = 5;
  static const String insufficientTasksHealthMessage =
      'Need at least 5 tasks to show vehicle health';

  // Returns the message to show when a vehicle has too few tasks for health.
  String? getVehicleHealthMessage(Vehicle vehicle) {
    if (vehicle.maintenanceSchedules.length < minimumTasksForVehicleHealth) {
      return insufficientTasksHealthMessage;
    }

    return null;
  }

  // Returns the average task-health percentage, or null when there are too few tasks.
  int? getVehicleHealthPercentage(Vehicle vehicle) {
    final schedules = vehicle.maintenanceSchedules;
    if (schedules.length < minimumTasksForVehicleHealth) {
      return null;
    }

    int totalScore = 0;
    for (final schedule in schedules) {
      final status = getMaintenanceStatus(vehicle: vehicle, schedule: schedule);

      totalScore += switch (status) {
        MaintenanceStatus.upcoming => 100,
        MaintenanceStatus.dueSoon => 75,
        MaintenanceStatus.due => 50,
        MaintenanceStatus.overdue => 0,
      };
    }

    return (totalScore / schedules.length).round(); // .round() converts number that has ( . ) to (int),
  }

  // Adds schedule to vehicle after validating its task and odometer data.
  void addMaintenanceTask({
    required Vehicle vehicle,
    required MaintenanceSchedule schedule,
  }) {
    // Rejects a task name containing only whitespace.
    if (schedule.taskName.trim().isEmpty) {
      throw ArgumentError('Task name cannot be empty.');
    }

    // Requires a positive interval when a kilometer interval is provided.
    if (schedule.intervalKilometers != null &&
        schedule.intervalKilometers! <= 0) {
      throw ArgumentError('Invalid kilometer interval.');
    }

    // Ensures the last service reading is valid for this vehicle.
    if (schedule.lastMaintenanceOdometer < 0 ||
        schedule.lastMaintenanceOdometer > vehicle.odometerKilometers) {
      throw ArgumentError('Invalid last maintenance odometer.');
    }

    vehicle.maintenanceSchedules.add(schedule);
  }

  // Removes schedule from vehicle, or throws if it is not attached.
  void deleteMaintenanceTask({
    required Vehicle vehicle,
    required MaintenanceSchedule schedule,
  }) {
    // Prevents deleting a task that is not attached to this vehicle.
    if (!vehicle.maintenanceSchedules.contains(schedule)) {
      throw StateError('Maintenance task does not exist.');
    }

    vehicle.maintenanceSchedules.remove(schedule);
  }

  // Returns the next service odometer from the last service reading and interval. Returns null when the schedule has no kilometer interval.
  int? calculateNextMaintenance(MaintenanceSchedule schedule) {
    // No interval means there is no next kilometer-based service reading.
    if (schedule.intervalKilometers == null) {
      return null;
    }

    return schedule.lastMaintenanceOdometer + schedule.intervalKilometers!;
  }

  // Returns kilometers until the next service; a negative value means overdue. Returns null when the schedule has no kilometer interval.
  int? calculateRemainingKilometers({
    required Vehicle vehicle,
    required MaintenanceSchedule schedule,
  }) {
    final next = calculateNextMaintenance(schedule);
    // No next service reading means remaining distance cannot be calculated.
    if (next == null) return null;

    return next - vehicle.odometerKilometers;
  }

  // Classifies the task as upcoming, due soon, due, or overdue for vehicle.
  MaintenanceStatus getMaintenanceStatus({
    required Vehicle vehicle,
    required MaintenanceSchedule schedule,
  }) {
    final remaining = calculateRemainingKilometers(
      vehicle: vehicle,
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
