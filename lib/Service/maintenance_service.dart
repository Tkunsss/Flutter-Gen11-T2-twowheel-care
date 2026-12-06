import '../model/vehicle.dart';
import '../model/maintenance_schedule.dart';
import '../model/maintenance_record.dart';
import '../model/expense.dart';
import '../model/vehicle_type.dart';

class MaintenanceService {
  // Change these values to adjust how early distance- and date-based reminders appear.
  static const int dueSoonKilometers = 200;
  static const int dueSoonDays = 14;

  // Default schedule data is maintained in model/maintenance_schedule.dart.
  static List<MaintenanceSchedule> defaultSchedulesFor(
    VehicleType vehicleType,
  ) {
    return MaintenanceSchedule.defaultsFor(vehicleType);
  }

  // Call when setting up a vehicle to add its type's defaults only once.
  void loadDefaultSchedules(Vehicle vehicle) {
    for (final schedule in MaintenanceSchedule.defaultsFor(vehicle.type)) {
      if (!vehicle.schedules.any(
        (existingSchedule) => existingSchedule.taskName == schedule.taskName,
      )) {
        vehicle.schedules.add(schedule);
      }
    }
  }

  // Add a user-selected schedule; duplicate task names are not allowed.
  void addSchedule(Vehicle vehicle, MaintenanceSchedule schedule) {
    if (vehicle.schedules.any(
      (existingSchedule) => existingSchedule.taskName == schedule.taskName,
    )) {
      throw StateError('Schedule "${schedule.taskName}" already exists');
    }

    vehicle.schedules.add(schedule);
  }

  // Change the validation below if odometer update rules need to change.
  void updateOdometer(Vehicle vehicle, int newKilometers) {
    if (newKilometers < 0) {
      throw ArgumentError('Distance cannot be negative');
    }

    if (newKilometers < vehicle.odometerKilometers) {
      throw ArgumentError('Distance cannot be lower than the current value');
    }

    vehicle.odometerKilometers = newKilometers;
  }

  // Record a task only after it has a schedule; optional currentDateTime helps
  // tests use a fixed clock instead of depending on the real current date.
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
      odometerKilometers: vehicle.odometerKilometers,
      expense: expense,
    );

    vehicle.records.add(record);
    return record;
  }

  // Change the dueSoon and overdue rules here. The minimum interval starts the
  // due-soon period; a maximum interval, when provided, marks the task overdue.
  MaintenanceStatus getStatus(
    Vehicle vehicle,
    MaintenanceSchedule schedule,
    DateTime currentDateTime,
  ) {
    final latestRecord = vehicle.lastRecordFor(schedule.taskName);

    final startingKilometers = latestRecord?.odometerKilometers ?? 0;
    final intervalStartDate = latestRecord?.date ?? vehicle.registeredAt;

    final kilometersUntilDueSoon = schedule.intervalKilometers == null
        ? null
        : startingKilometers +
              schedule.intervalKilometers! -
              vehicle.odometerKilometers;

    final kilometersUntilOverdue = schedule.maxIntervalKilometers == null
        ? kilometersUntilDueSoon
        : startingKilometers +
              schedule.maxIntervalKilometers! -
              vehicle.odometerKilometers;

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

  // Uses getStatus so reminder lists follow the same status rules.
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

  // Change this calculation if expenses gain other cost fields or currencies.
  double calculateTotalExpenses(Vehicle vehicle) {
    return vehicle.records.fold(
      0.0,
      (total, record) => total + (record.expense?.amount ?? 0),
    );
  }

  // Returns a sorted copy, leaving the vehicle's stored record order unchanged.
  List<MaintenanceRecord> getHistory(Vehicle vehicle) {
    final historyRecords = List<MaintenanceRecord>.of(vehicle.records);
    historyRecords.sort(
      (earlierRecord, laterRecord) =>
          laterRecord.date.compareTo(earlierRecord.date),
    );
    return historyRecords;
  }

  // Remove by task name; change this method if schedules later need identifiers.
  void removeSchedule(Vehicle vehicle, String taskName) {
    final originalScheduleCount = vehicle.schedules.length;

    vehicle.schedules.removeWhere((schedule) => schedule.taskName == taskName);

    if (vehicle.schedules.length == originalScheduleCount) {
      throw ArgumentError('No schedule for task "$taskName"');
    }
  }
}
