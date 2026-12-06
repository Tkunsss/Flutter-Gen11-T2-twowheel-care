// Stores details of completed vehicle maintenance.
class MaintenanceRecord {
  final int? id; // Stores the unique ID of the maintenance record.
  final String taskName; // Stores the name of the completed maintenance task.
  final int odometerKilometers; // Stores the odometer reading when maintenance was completed.
  final DateTime
  maintenanceDate; // Stores the date when maintenance was completed.
  MaintenanceRecord({
    this.id,
    required this.taskName,
    required this.odometerKilometers,
    required this.maintenanceDate,
  });
}
// MaintenanceRecord = What has already been done.
