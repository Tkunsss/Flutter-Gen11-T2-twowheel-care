import 'vehicle_type.dart';
import 'maintenance_schedule.dart';
import 'maintenance_record.dart';

class Vehicle {
  final String identifier;
  String name;
  final VehicleType type;
  final DateTime registeredAt;
  int odometerKilometers;
  final List<MaintenanceSchedule> schedules = [];
  final List<MaintenanceRecord> records = [];

  Vehicle({
    required this.identifier,
    required this.name,
    required this.type,
    required this.registeredAt,
    this.odometerKilometers = 0,
  });

  MaintenanceRecord? lastRecordFor(String taskName) {
    final list = records
        .where((record) => record.taskName == taskName)
        .toList();
    if (list.isEmpty) return null;
    list.sort(
      (earlierRecord, laterRecord) =>
          laterRecord.date.compareTo(earlierRecord.date),
    );
    return list.first;
  }
}
