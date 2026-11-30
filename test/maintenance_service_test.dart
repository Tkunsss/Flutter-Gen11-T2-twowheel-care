// Import Flutter's testing tools and the application's classes used in these tests.
import 'package:flutter_test/flutter_test.dart';
import 'package:two_wheel_care/model/vehicle.dart';
import 'package:two_wheel_care/model/vehicle_type.dart';
import 'package:two_wheel_care/model/expense.dart';
import 'package:two_wheel_care/model/maintenance_schedule.dart';
import 'package:two_wheel_care/service/maintenance_service.dart';

void main() {
  // These variables are declared with late because they are initialized
  late MaintenanceService service;
  late Vehicle bike;

  final now = DateTime(2026, 2, 1);

  setUp(() {
    // Create a new MaintenanceService for each test.
    service = MaintenanceService();

    // Create a motorcycle object with an initial registration date.
    bike = Vehicle(
      identifier: 'vehicleOne',
      name: 'Honda Xr230',
      type: VehicleType.motorcycle,
      registeredAt: DateTime(2026, 1, 1),
    );

    // Add an oil change schedule after every 3000 kilometers or 6 months.
    service.addSchedule(
      bike,
      MaintenanceSchedule(
        'Oil change',
        intervalKilometers: 3000,
        intervalMonths: 6,
      ),
    );

    // Add a brake check schedule after every 10000 kilometers.
    service.addSchedule(
      bike,
      MaintenanceSchedule('Brake check', intervalKilometers: 10000),
    );
  });

  //Normal

  test('records maintenance with expense and sums total', () {
    service.updateOdometer(bike, 1000);

    // Record an oil change with a $15 expense.
    service.recordMaintenance(
      bike,
      'Oil change',
      DateTime(2026, 1, 20),
      expense: Expense(15),
      currentDateTime: now,
    );

    // Confirm that one maintenance record was created.
    expect(bike.records.length, 1);

    // Confirm that the total expense is calculated as 15.
    expect(service.calculateTotalExpenses(bike), 15);
  });

  test('status is ok when far from interval', () {
    service.updateOdometer(bike, 1000);

    expect(
      service.getStatus(bike, bike.schedules[0], now),
      MaintenanceStatus.ok,
    );
  });

  test('due reminders contain only due or overdue tasks', () {
    service.updateOdometer(bike, 3100);

    final due = service.getDueReminders(bike, now);

    // Only "Oil change" should be returned because the brake task
    expect(due.map((schedule) => schedule.taskName), ['Oil change']);
  });

  // Invalid

  test('rejects record for a task without schedule', () {
    // "Tire change" does not have a maintenance schedule.
    expect(
      () => service.recordMaintenance(
        bike,
        'Tire change',
        DateTime(2026, 1, 20),
        currentDateTime: now,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects record dated in the future', () {
    // March 1 is later than the fixed current date, February 1.
    expect(
      () => service.recordMaintenance(
        bike,
        'Oil change',
        DateTime(2026, 3, 1),
        currentDateTime: now,
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects odometer lower than current value', () {
    service.updateOdometer(bike, 2000);

    // Attempting to lower the odometer should be rejected.
    expect(
      () => service.updateOdometer(bike, 1500),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('rejects duplicate schedule name', () {
    // Adding another schedule with the same name should be rejected.
    expect(
      () => service.addSchedule(
        bike,
        MaintenanceSchedule('Oil change', intervalKilometers: 1000),
      ),
      throwsA(isA<StateError>()),
    );
  });

  //Boundary

  test('status is dueSoon at 100 kilometers before interval', () {
    // This is exactly 100 kilometers below the 3000 kilometers oil interval.
    service.updateOdometer(bike, 2900);

    expect(
      service.getStatus(bike, bike.schedules[0], now),
      MaintenanceStatus.dueSoon,
    );
  });

  test('status is overdue exactly at the interval (3100 kilometers)', () {
    service.updateOdometer(bike, 3100);

    // the schedule is overdue.
    expect(
      service.getStatus(bike, bike.schedules[0], now),
      MaintenanceStatus.overdue,
    );
  });

  test('range schedule is due soon at minimum and overdue at maximum', () {
    final rangeBike = Vehicle(
      identifier: 'vehicleTwo',
      name: 'Range motorcycle',
      type: VehicleType.motorcycle,
      registeredAt: DateTime(2026, 1, 1),
    );
    final rangeSchedule = MaintenanceSchedule(
      'Chain',
      intervalKilometers: 500,
      maxIntervalKilometers: 1000,
    );
    service.addSchedule(rangeBike, rangeSchedule);

    service.updateOdometer(rangeBike, 500);
    expect(
      service.getStatus(rangeBike, rangeSchedule, now),
      MaintenanceStatus.dueSoon,
    );

    service.updateOdometer(rangeBike, 1000);
    expect(
      service.getStatus(rangeBike, rangeSchedule, now),
      MaintenanceStatus.overdue,
    );
  });

  test('loads motorcycle or bicycle default schedules for vehicle type', () {
    final motorcycle = Vehicle(
      identifier: 'motorcycleOne',
      name: 'Motorcycle',
      type: VehicleType.motorcycle,
      registeredAt: DateTime(2026, 1, 1),
    );
    final bicycle = Vehicle(
      identifier: 'bicycleOne',
      name: 'Bicycle',
      type: VehicleType.bicycle,
      registeredAt: DateTime(2026, 1, 1),
    );

    service.loadDefaultSchedules(motorcycle);
    service.loadDefaultSchedules(bicycle);

    expect(motorcycle.schedules, isNotEmpty);
    expect(bicycle.schedules, isNotEmpty);
    expect(
      motorcycle.schedules.any(
        (schedule) => schedule.taskName == 'Engine oil & oil filter',
      ),
      isTrue,
    );
    expect(
      bicycle.schedules.any(
        (schedule) => schedule.taskName == 'Chain stretch check',
      ),
      isTrue,
    );
  });
}
