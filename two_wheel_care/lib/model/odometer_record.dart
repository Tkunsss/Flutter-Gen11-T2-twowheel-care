class OdometerRecord {
  final int id;
  final int odometerKilometers;

  // Total distance traveled, including any odometer rollover.
  final int totalKilometers;

  final DateTime recordedDate;

  OdometerRecord({
    required this.id,
    required this.odometerKilometers,
    int? totalKilometers,
    required this.recordedDate,
  }) : totalKilometers = totalKilometers ?? odometerKilometers;
}
