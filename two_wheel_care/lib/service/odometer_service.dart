// Updates vehicle odometer readings and calculates traveled distance.
import '../model/vehicle.dart';
import '../model/odometer_record.dart';

class OdometerService {
  // Stores the reading before the latest update for each motorcycle.
  final Map<Motorcycle, OdometerRecord> _previousReadings = {};

  int _nextRecordId = 1;

  // Updates a motorcycle's odometer.
  // For rollover, set rollover to true and provide maximumReading.
  OdometerRecord updateOdometer(
    Motorcycle motorcycle,
    int newReading, {
    bool rollover = false,
    int? maximumReading,
    DateTime? recordedDate,
  }) {
    final oldRecord = motorcycle.currentOdometer;
    final oldReading = oldRecord.odometerKilometers;

    if (newReading < 0) {
      throw ArgumentError('Odometer cannot be negative.');
    }

    if (newReading == oldReading) {
      throw ArgumentError('New odometer reading must be different.');
    }

    if (newReading < oldReading && (!rollover || maximumReading == null)) {
      throw ArgumentError('Odometer cannot decrease without a valid rollover.');
    }

    if (rollover) {
      if (maximumReading == null ||
          maximumReading <= 0 ||
          oldReading > maximumReading ||
          newReading > maximumReading ||
          newReading >= oldReading) {
        throw ArgumentError('Invalid rollover reading.');
      }
    }

    final distance = calculateDistance(
      previousReading: oldReading,
      currentReading: newReading,
      maximumReading: rollover ? maximumReading : null,
    );

    final newRecord = OdometerRecord(
      id: _nextRecordId++,
      odometerKilometers: newReading,
      totalKilometers: oldRecord.totalKilometers + distance,
      recordedDate: recordedDate ?? DateTime.now(),
    );

    _previousReadings[motorcycle] = oldRecord;
    motorcycle.currentOdometer = newRecord;
    motorcycle.odometerHistory.add(newRecord);

    return newRecord;
  }

  // Reverts the most recent odometer update.
  void undoLastUpdate(Motorcycle motorcycle) {
    final previousReading = _previousReadings.remove(motorcycle);

    if (previousReading == null) {
      throw StateError('No odometer update is available to undo.');
    }

    if (motorcycle.odometerHistory.isNotEmpty &&
        identical(
          motorcycle.odometerHistory.last,
          motorcycle.currentOdometer,
        )) {
      motorcycle.odometerHistory.removeLast();
    }

    motorcycle.currentOdometer = previousReading;
  }

  // Returns the distance traveled between two physical readings.
  int calculateDistance({
    required int previousReading,
    required int currentReading,
    int? maximumReading,
  }) {
    if (previousReading < 0 || currentReading < 0) {
      throw ArgumentError('Odometer readings cannot be negative.');
    }

    if (currentReading >= previousReading) {
      return currentReading - previousReading;
    }

    if (maximumReading == null ||
        maximumReading <= 0 ||
        previousReading > maximumReading ||
        currentReading > maximumReading) {
      throw ArgumentError('Invalid odometer rollover.');
    }

    return (maximumReading - previousReading) + currentReading + 1;
  }

  // Returns a read-only view of the motorcycle's odometer history.
  List<OdometerRecord> getOdometerHistory(Motorcycle motorcycle) {
    return List.unmodifiable(motorcycle.odometerHistory);
  }

  bool canUndo(Motorcycle motorcycle) {
    return _previousReadings.containsKey(motorcycle);
  }
}
