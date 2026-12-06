// Defines a vehicle and its maintenance schedules and records.
import 'maintenance_record.dart';
import 'maintenance_schedule.dart';

enum VehicleType { motorcycle, bike }

class Vehicle {
  final int? id; // Stores the unique ID of the vehicle.
  String vehicleName; // Stores the name of the vehicle.
  VehicleType
  vehicleType; // Stores whether the vehicle is a motorcycle or bike.
  int odometerKilometers; // Stores the vehicle's current odometer reading in kilometers.
  final List<MaintenanceSchedule> maintenanceSchedules =
      []; // Stores all maintenance schedules belonging to this vehicle.
  final List<MaintenanceRecord> maintenanceRecords =
      []; // Stores the maintenance history of this vehicle.

  Vehicle({
    this.id,
    required this.vehicleName,
    required this.vehicleType,
    required this.odometerKilometers,
  });
}
