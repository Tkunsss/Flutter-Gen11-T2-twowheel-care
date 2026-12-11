import 'package:two_wheel_care/model/odometer_record.dart';

import 'maintenance_schedule.dart';

class Vehicle {
  final int id;
  List<Motorcycle> motorcycles = [];

  Vehicle({required this.id});
}

class Motorcycle {
  final int id;
  String motorcycleName;
  String? model;

  // The latest physical odometer reading.
  OdometerRecord currentOdometer;

  String? notes;

  final List<MaintenanceSchedule> maintenanceSchedules = [];

  // Includes the initial reading and every later odometer update.
  final List<OdometerRecord> odometerHistory = [];

  Motorcycle({
    required this.id,
    required this.motorcycleName,
    this.model,
    required this.currentOdometer,
    this.notes,
  }) {
    odometerHistory.add(currentOdometer);
  }

  // Accumulated distance used for maintenance calculations.
  int get totalKilometers => currentOdometer.totalKilometers;
}
