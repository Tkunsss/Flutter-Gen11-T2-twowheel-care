// Registers, updates, and retrieves vehicles.
import '../model/vehicle.dart';

class VehicleService {
  final List<Vehicle> _vehicles = [];

  List<Vehicle> get vehicles => List.unmodifiable(_vehicles);

  Vehicle registerVehicle({
    required String vehicleName,
    required VehicleType vehicleType,
    required int odometerKilometers,
  }) {
    // Rejects vehicle names containing only whitespace.
    if (vehicleName.trim().isEmpty) {
      throw ArgumentError('Vehicle name cannot be empty.');
    }

    // Prevents registering a negative odometer reading.
    if (odometerKilometers < 0) {
      throw ArgumentError('Odometer cannot be negative.');
    }

    final vehicle = Vehicle(
      vehicleName: vehicleName.trim(),
      vehicleType: vehicleType,
      odometerKilometers: odometerKilometers,
    );

    _vehicles.add(vehicle);
    return vehicle;
  }

  void updateVehicleInfo({
    required Vehicle vehicle,
    required String vehicleName,
    required VehicleType vehicleType,
  }) {
    // Ensures the vehicle belongs to this service before updating it.
    if (!_vehicles.contains(vehicle)) {
      throw ArgumentError('Vehicle does not exist.');
    }

    // Rejects a replacement name containing only whitespace.
    if (vehicleName.trim().isEmpty) {
      throw ArgumentError('Vehicle name cannot be empty.');
    }

    vehicle.vehicleName = vehicleName.trim();
    vehicle.vehicleType = vehicleType;
  }

  Vehicle getVehicle() {
    // Reports that no vehicle can be returned when none are registered.
    if (_vehicles.isEmpty) {
      throw StateError('No vehicle registered.');
    }

    return _vehicles.first;
  }
}
