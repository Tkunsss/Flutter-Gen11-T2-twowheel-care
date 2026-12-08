// Updates vehicle odometer readings and calculates traveled distance.
import '../model/vehicle.dart';

class OdometerService {
  final Map<Vehicle, int> _previousReadings = {};

  // Updates a vehicle's odometer, allowing a lower reading only for rollover. Set rollover to true and provide maximumReading when the odometer
  void updateOdometer(
    Vehicle vehicle,
    int newReading, { // extra settings
    bool rollover = false,
    int? maximumReading,
  }) {
    // Rejects readings that cannot be valid odometer values.
    if (newReading < 0) {
      throw ArgumentError('Odometer cannot be negative.');
    }
    // Checks the supplied maximum and reading before accepting rollover data.
    if (rollover && maximumReading != null) {
      // check the maximum is zero or negative or less than the vehicle’s current reading or new reading 10000 > maximum reading 9999
      if (maximumReading <= 0 ||
          maximumReading < vehicle.odometerKilometers ||
          newReading > maximumReading) {
        throw ArgumentError('Invalid rollover reading.');
      }
    }
    // Avoids writing the current reading again.
    if (newReading == vehicle.odometerKilometers) {
      return;
    }
    // check if newReading is less than the current and rollover is off or maximumReading is missing
    if (newReading < vehicle.odometerKilometers) {
      if (!rollover || maximumReading == null) {
        throw ArgumentError(
          'Odometer cannot decrease without a valid rollover.',
        );
      }
    }
    // save the old reading, then update the vehicle:
    _previousReadings[vehicle] = vehicle.odometerKilometers;
    vehicle.odometerKilometers = newReading;
  }

  // Reverts the vehicle's most recent odometer update. Can only undo one update per vehicle and throws if there is no update
  void undoLastUpdate(Vehicle vehicle) {
    final previousReading = _previousReadings.remove(
      vehicle,
    ); // make it not undo twice
    if (previousReading == null) {
      throw StateError('No odometer update is available to undo.');
    }

    vehicle.odometerKilometers = previousReading;
  }

  // Returns the distance traveled between readings, including a rollover when maximumReading is provided.
  int calculateDistance({
    required int previousReading,
    required int currentReading,
    int? maximumReading,
  }) {
    // Rejects invalid negative odometer readings.
    if (previousReading < 0 || currentReading < 0) {
      throw ArgumentError('Odometer readings cannot be negative.');
    }
    // Uses subtraction when the reading has not rolled over.
    if (currentReading >= previousReading) {
      return currentReading - previousReading;
    }
    // Ensures both readings are within the supplied rollover maximum.
    if (maximumReading == null ||
        previousReading > maximumReading ||
        currentReading > maximumReading) {
      throw ArgumentError('Invalid odometer rollover.');
    }
    // Adds the distance before and after the odometer rolled over.
    return (maximumReading - previousReading) +
        currentReading + 1; // avoid steping on 0
  }
}
