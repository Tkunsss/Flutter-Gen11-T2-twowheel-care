// Defines a maintenance task and its service interval.
class MaintenanceSchedule {
  final int? id; // Stores the unique ID of the maintenance schedule
  final String taskName; // Stores the name of the maintenance task.
  final int?
  intervalKilometers; // Stores the kilometer interval for the next maintenance.
  int lastMaintenanceOdometer; // Stores the odometer reading when the last maintenance was completed.
  DateTime? lastMaintenanceDate; // Stores the date when the last maintenance was completed.
  MaintenanceSchedule({
    this.id,
    required this.taskName,
    this.intervalKilometers,
    required this.lastMaintenanceOdometer,
    this.lastMaintenanceDate,
  });
}
// MaintenanceSchedule = What needs to be done.
