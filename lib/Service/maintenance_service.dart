import '../model/vehicle.dart';
import '../model/maintenance_schedule.dart';
import '../model/maintenance_record.dart';
import '../model/expense.dart';
import '../model/vehicle_type.dart';

class MaintenanceService {
  static const int dueSoonKilometers = 200;
  static const int dueSoonDays = 14;

  // Get default schedules based on vehicle type.
  static List<MaintenanceSchedule> defaultSchedulesFor(
    VehicleType vehicleType,
  ) {
    return MaintenanceSchedule.defaultsFor(vehicleType);
  }

  // Load default schedules without adding duplicates.
  void loadDefaultSchedules(Vehicle vehicle) {
    for (final schedule in MaintenanceSchedule.defaultsFor(vehicle.type)) {
      if (!vehicle.schedules.any(
        (existingSchedule) => existingSchedule.taskName == schedule.taskName,
      )) {
        vehicle.schedules.add(schedule);
      }
    }
  }

  // Add a new maintenance schedule.
  void addSchedule(Vehicle vehicle, MaintenanceSchedule schedule) {
    if (vehicle.schedules.any(
      (existingSchedule) => existingSchedule.taskName == schedule.taskName,
    )) {
      throw StateError('Schedule "${schedule.taskName}" already exists');
    }

    vehicle.schedules.add(schedule);
  }

  // Update the vehicle's odometer.
  void updateOdometer(Vehicle vehicle, int newKilometers) {
    if (newKilometers < 0) {
      throw ArgumentError('Distance cannot be negative');
    }

    if (newKilometers < vehicle.odometerKm) {
      throw ArgumentError('Distance cannot be lower than the current value');
    }

    vehicle.odometerKm = newKilometers;
  }

  // Save a completed maintenance task.
  MaintenanceRecord recordMaintenance(
    Vehicle vehicle,
    String taskName,
    DateTime serviceDate, {
    Expense? expense,
    DateTime? currentDateTime,
  }) {
    final currentDate = currentDateTime ?? DateTime.now();

    if (!vehicle.schedules.any((schedule) => schedule.taskName == taskName)) {
      throw ArgumentError('No schedule for task "$taskName"');
    }

    if (serviceDate.isAfter(currentDate)) {
      throw ArgumentError('Maintenance date cannot be in the future');
    }

    final record = MaintenanceRecord(
      taskName: taskName,
      date: serviceDate,
      odometerKm: vehicle.odometerKm,
      expense: expense,
    );

    vehicle.records.add(record);
    return record;
  }

  // Check the current status of a maintenance task.
  MaintenanceStatus getStatus(
    Vehicle vehicle,
    MaintenanceSchedule schedule,
    DateTime currentDateTime,
  ) {
    final latestRecord = vehicle.lastRecordFor(schedule.taskName);

    final startingKilometers = latestRecord?.odometerKm ?? 0;
    final intervalStartDate = latestRecord?.date ?? vehicle.registeredAt;

    final kilometersUntilDueSoon = schedule.intervalKm == null
        ? null
        : startingKilometers + schedule.intervalKm! - vehicle.odometerKm;

    final kilometersUntilOverdue = schedule.maxIntervalKm == null
        ? kilometersUntilDueSoon
        : startingKilometers + schedule.maxIntervalKm! - vehicle.odometerKm;

    final dueSoonDate = schedule.intervalMonths == null
        ? null
        : DateTime(
            intervalStartDate.year,
            intervalStartDate.month + schedule.intervalMonths!,
            intervalStartDate.day,
          );

    final overdueDate = schedule.maxIntervalMonths == null
        ? dueSoonDate
        : DateTime(
            intervalStartDate.year,
            intervalStartDate.month + schedule.maxIntervalMonths!,
            intervalStartDate.day,
          );

    if ((kilometersUntilOverdue != null && kilometersUntilOverdue <= 0) ||
        (overdueDate != null && !currentDateTime.isBefore(overdueDate))) {
      return MaintenanceStatus.overdue;
    }

    if ((kilometersUntilDueSoon != null &&
            kilometersUntilDueSoon <= dueSoonKilometers) ||
        (dueSoonDate != null &&
            dueSoonDate.difference(currentDateTime).inDays <= dueSoonDays)) {
      return MaintenanceStatus.dueSoon;
    }

    return MaintenanceStatus.ok;
  }

  // Get schedules that need attention.
  List<MaintenanceSchedule> getDueReminders(
    Vehicle vehicle,
    DateTime currentDateTime,
  ) {
    return vehicle.schedules
        .where(
          (schedule) =>
              getStatus(vehicle, schedule, currentDateTime) !=
              MaintenanceStatus.ok,
        )
        .toList();
  }

  // Calculate the total maintenance cost.
  double calculateTotalExpenses(Vehicle vehicle) {
    return vehicle.records.fold(
      0.0,
      (total, record) => total + (record.expense?.amount ?? 0),
    );
  }

  // Get maintenance history, newest record first.
  List<MaintenanceRecord> getHistory(Vehicle vehicle) {
    final historyRecords = List<MaintenanceRecord>.of(vehicle.records);
    historyRecords.sort(
      (earlierRecord, laterRecord) =>
          laterRecord.date.compareTo(earlierRecord.date),
    );
    return historyRecords;
  }

  // Remove a maintenance schedule.
  void removeSchedule(Vehicle vehicle, String taskName) {
    final originalScheduleCount = vehicle.schedules.length;

    vehicle.schedules.removeWhere((schedule) => schedule.taskName == taskName);

    if (vehicle.schedules.length == originalScheduleCount) {
      throw ArgumentError('No schedule for task "$taskName"');
    }
  }
}
