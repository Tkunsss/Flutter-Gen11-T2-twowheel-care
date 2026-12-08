// Registers, updates, and retrieves vehicles.
import '../model/vehicle.dart';

class VehicleService {
  Vehicle? _vehicle; // hold the vehicle data stored object

  // Creates and stores a vehicle using its name, type, and starting odometer.
  Vehicle registerVehicle({
    required String vehicleName,
    required VehicleType vehicleType,
    required int odometerKilometers,
  }) {
    if (_vehicle != null) {
      throw StateError('A vehicle is already registered.');
    }
    // Rejects vehicle names containing only whitespace.
    if (vehicleName.trim().isEmpty) { // if user input spaces it not accepted as a valid name
      throw ArgumentError('Vehicle name cannot be empty.');
    }
    // Prevents registering a negative odometer reading.
    if (odometerKilometers < 0) {
      throw ArgumentError('Odometer cannot be negative.');
    }

    final vehicle = Vehicle(
      vehicleName: vehicleName,
      vehicleType: vehicleType,
      odometerKilometers: odometerKilometers,
    );

    _vehicle = vehicle;
    return vehicle;
  }

  // Changes the name and type of a vehicle already registered here.
  void updateVehicleInfo({
    required Vehicle vehicle,
    required String vehicleName,
    required VehicleType vehicleType,
  }) {
    // Ensures the vehicle belongs to this service before updating it.
    if (_vehicle != vehicle) {
      throw ArgumentError('Vehicle does not exist.');
    }
    // Rejects a replacement name containing only whitespace.
    if (vehicleName.trim().isEmpty) {
      throw ArgumentError('Vehicle name cannot be empty.');
    }
    // for updating the vehicle name and type
    vehicle.vehicleName = vehicleName;
    vehicle.vehicleType = vehicleType; 
  }

  // Returns the registered vehicle, or throws if none is registered.
  Vehicle getVehicle() {
    final vehicle = _vehicle;
    if (vehicle == null) {
      throw StateError('No vehicle registered.');
    }

    return vehicle;
  }
}
