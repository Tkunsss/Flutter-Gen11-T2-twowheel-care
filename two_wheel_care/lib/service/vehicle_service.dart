// Registers, updates, and retrieves vehicles.
import '../model/vehicle.dart';
import '../model/odometer_record.dart';

class VehicleService {
  Vehicle? _vehicle; // hold the vehicle data stored object
  int _nextVehicleId = 1;
  int _nextMotorcycleId = 1;
  int _nextOdometerRecordId = 1;

  // Creates and stores a motorcycle in the locally managed vehicle.
  Motorcycle registerVehicle({
    required String vehicleName,
    String? model,
    required int odometerKilometers,
    String? notes,
  }) {
    // Rejects vehicle names containing only whitespace.
    if (vehicleName.trim().isEmpty) {
      // if user input spaces it not accepted as a valid name
      throw ArgumentError('Vehicle name cannot be empty.');
    }
    // Prevents registering a negative odometer reading.
    if (odometerKilometers < 0) {
      throw ArgumentError('Odometer cannot be negative.');
    }

    _vehicle ??= Vehicle(id: _nextVehicleId++);

    final initialOdometer = OdometerRecord(
      id: _nextOdometerRecordId++,
      odometerKilometers: odometerKilometers,
      totalKilometers: odometerKilometers,
      recordedDate: DateTime.now(),
    );

    final motorcycle = Motorcycle(
      id: _nextMotorcycleId++,
      motorcycleName: vehicleName,
      model: model,
      currentOdometer: initialOdometer,
      notes: notes,
    );

    // Motorcycle constructor automatically adds the initial reading
    // to odometerHistory.
    _vehicle!.motorcycles.add(motorcycle);
    return motorcycle;
  }

  // Changes the editable vehicle details.
  void updateVehicleInfo({
    required Motorcycle motorcycle,
    required String vehicleName,
    String? model,
    String? notes,
  }) {
    // Ensures the vehicle belongs to this service before updating it.
    if (_vehicle?.motorcycles.contains(motorcycle) != true) {
      throw ArgumentError('Vehicle does not exist.');
    }
    // Rejects a replacement name containing only whitespace.
    if (vehicleName.trim().isEmpty) {
      throw ArgumentError('Vehicle name cannot be empty.');
    }
    motorcycle.motorcycleName = vehicleName;
    motorcycle.model = model;
    motorcycle.notes = notes;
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
