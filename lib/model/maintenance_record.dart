import 'expense.dart';

class MaintenanceRecord {
  final String taskName;
  final DateTime date;
  final int odometerKilometers;
  final Expense? expense;

  MaintenanceRecord({
    required this.taskName,
    required this.date,
    required this.odometerKilometers,
    this.expense,
  });
}
