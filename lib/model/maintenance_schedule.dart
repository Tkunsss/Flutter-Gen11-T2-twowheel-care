import 'vehicle_type.dart';

enum MaintenanceStatus { ok, dueSoon, overdue }

class MaintenanceSchedule {
  final String taskName;
  final int? intervalKm;
  final int? maxIntervalKm;
  final int? intervalMonths;
  final int? maxIntervalMonths;

  MaintenanceSchedule(
    this.taskName, {
    this.intervalKm,
    this.maxIntervalKm,
    this.intervalMonths,
    this.maxIntervalMonths,
  }) {
    if (taskName.trim().isEmpty) throw ArgumentError('Task name is required');
    if ((intervalKm ?? 0) <= 0 && (intervalMonths ?? 0) <= 0) {
      throw ArgumentError('Set a positive interval in km or months');
    }
    if (maxIntervalKm != null &&
        (intervalKm == null || maxIntervalKm! < intervalKm!)) {
      throw ArgumentError('Maximum km interval must not be lower than minimum');
    }
    if (maxIntervalMonths != null &&
        (intervalMonths == null || maxIntervalMonths! < intervalMonths!)) {
      throw ArgumentError(
        'Maximum month interval must not be lower than minimum',
      );
    }
  }

  static List<MaintenanceSchedule> defaultsFor(VehicleType type) {
    if (type == VehicleType.motorcycle) {
      return [
        MaintenanceSchedule('Drive chain', intervalKm: 500, maxIntervalKm: 1000),
        MaintenanceSchedule('Tire pressure & tread check', intervalKm: 500, maxIntervalKm: 1000),
        MaintenanceSchedule('Break-in engine oil & oil filter', intervalKm: 1000),
        MaintenanceSchedule('Engine air filter - foam/cotton', intervalKm: 3000, maxIntervalKm: 5000),
        MaintenanceSchedule('Engine oil & oil filter', intervalKm: 3000, maxIntervalKm: 6000),
        MaintenanceSchedule('Clutch & throttle cables - lubrication', intervalKm: 5000),
        MaintenanceSchedule('Wheel spokes', intervalKm: 5000, maxIntervalKm: 10000),
        MaintenanceSchedule('Pivot bolts', intervalKm: 6000, maxIntervalKm: 10000),
        MaintenanceSchedule('Oil strainer / mesh screen', intervalKm: 6000, maxIntervalKm: 12000),
        MaintenanceSchedule('Front & rear tires', intervalKm: 8000, maxIntervalKm: 15000),
        MaintenanceSchedule('Inner tubes & rim strips', intervalKm: 8000, maxIntervalKm: 15000),
        MaintenanceSchedule('Copper/nickel spark plug', intervalKm: 10000, maxIntervalKm: 12000),
        MaintenanceSchedule('Brake pads', intervalKm: 10000, maxIntervalKm: 20000),
        MaintenanceSchedule('Valve clearances - air-cooled engine', intervalKm: 12000, maxIntervalKm: 16000),
        MaintenanceSchedule('Paper air filter', intervalKm: 12000, maxIntervalKm: 20000),
        MaintenanceSchedule('Steering head & swingarm/linkage bearings', intervalKm: 15000, maxIntervalKm: 20000),
        MaintenanceSchedule('Front fork oil', intervalKm: 15000, maxIntervalKm: 25000),
        MaintenanceSchedule('Fork seals & dust wipers', intervalKm: 15000, maxIntervalKm: 30000),
        MaintenanceSchedule('Clutch & throttle cables - replacement', intervalKm: 20000),
        MaintenanceSchedule('Drive chain & sprockets', intervalKm: 20000, maxIntervalKm: 30000),
        MaintenanceSchedule('Chain slider / guide', intervalKm: 20000, maxIntervalKm: 30000),
        MaintenanceSchedule('Brake fluid & hydraulic clutch fluid', intervalKm: 20000, maxIntervalKm: 30000),
        MaintenanceSchedule('Iridium spark plug', intervalKm: 20000, maxIntervalKm: 30000),
        MaintenanceSchedule('Wheel bearings & dust seals', intervalKm: 20000, maxIntervalKm: 30000),
        MaintenanceSchedule('Handgrips & footpeg rubbers', intervalKm: 20000, maxIntervalKm: 30000),
        MaintenanceSchedule('Fuel filter', intervalKm: 20000, maxIntervalKm: 40000),
        MaintenanceSchedule('Valve clearances - liquid-cooled engine', intervalKm: 24000, maxIntervalKm: 40000),
        MaintenanceSchedule('Cush drive rubbers', intervalKm: 25000, maxIntervalKm: 40000),
        MaintenanceSchedule('Steering head bearings - replacement', intervalKm: 30000),
        MaintenanceSchedule('Engine coolant', intervalKm: 30000, maxIntervalKm: 40000),
        MaintenanceSchedule('Fuel hoses & vacuum lines', intervalKm: 30000, maxIntervalKm: 40000),
        MaintenanceSchedule('Rear shock absorber', intervalKm: 30000, maxIntervalKm: 50000),
        MaintenanceSchedule('Clutch friction & steel plates', intervalKm: 30000, maxIntervalKm: 60000),
        MaintenanceSchedule('Rubber brake hoses & caliper/master cylinder seals', intervalKm: 40000, maxIntervalKm: 50000),
        MaintenanceSchedule('Radiator hoses', intervalKm: 40000, maxIntervalKm: 50000),
        MaintenanceSchedule('Brake rotors / discs', intervalKm: 40000, maxIntervalKm: 60000),
        MaintenanceSchedule('Timing chain & tensioner', intervalKm: 50000, maxIntervalKm: 80000),
        MaintenanceSchedule('Piston rings & top-end gaskets', intervalKm: 50000, maxIntervalKm: 100000),
        MaintenanceSchedule('Battery', intervalMonths: 24, maxIntervalMonths: 48),
        MaintenanceSchedule('Tires - age replacement', intervalMonths: 60, maxIntervalMonths: 72),
      ];
    }

   return [
      MaintenanceSchedule('Tire air pressure', intervalKm: 50, maxIntervalKm: 100),
      MaintenanceSchedule('Chain - wipe & lube', intervalKm: 150, maxIntervalKm: 300),
      MaintenanceSchedule('Bolt & axle check', intervalKm: 500, maxIntervalKm: 1000),
      MaintenanceSchedule('Wheel trueness & spoke tension', intervalKm: 500, maxIntervalKm: 1000),
      MaintenanceSchedule('Tubeless tire sealant', intervalKm: 1000, maxIntervalKm: 2000, intervalMonths: 3, maxIntervalMonths: 6),
      MaintenanceSchedule('Brake pads', intervalKm: 1500, maxIntervalKm: 3000),
      MaintenanceSchedule('Derailleur & brake cable tension', intervalKm: 1500, maxIntervalKm: 3000),
      MaintenanceSchedule('Front suspension lower-leg service', intervalKm: 2000, maxIntervalKm: 3000),
      MaintenanceSchedule('Chain stretch check', intervalKm: 2000, maxIntervalKm: 4000),
      MaintenanceSchedule('Rear tire', intervalKm: 3000, maxIntervalKm: 5000),
      MaintenanceSchedule('Handlebar tape or grips', intervalKm: 3000, maxIntervalKm: 5000),
      MaintenanceSchedule('Hydraulic disc brake fluid', intervalKm: 3000, maxIntervalKm: 6000, intervalMonths: 12, maxIntervalMonths: 24),
      MaintenanceSchedule('Shift & brake cables and housing', intervalKm: 4000, maxIntervalKm: 6000),
      MaintenanceSchedule('Front tire', intervalKm: 4000, maxIntervalKm: 8000),
      MaintenanceSchedule('Rear suspension air-can service', intervalKm: 5000, maxIntervalKm: 8000),
      MaintenanceSchedule('Cassette / rear sprockets', intervalKm: 5000, maxIntervalKm: 10000),
      MaintenanceSchedule('Headset bearings', intervalKm: 5000, maxIntervalKm: 10000),
      MaintenanceSchedule('Bottom bracket bearings', intervalKm: 5000, maxIntervalKm: 10000),
      MaintenanceSchedule('Wheel hub bearings & freehub', intervalKm: 5000, maxIntervalKm: 10000),
      MaintenanceSchedule('Pedal bearings & cleats', intervalKm: 5000, maxIntervalKm: 10000),
      MaintenanceSchedule('Brake rotors', intervalKm: 6000, maxIntervalKm: 10000),
      MaintenanceSchedule('Derailleur pulleys', intervalKm: 6000, maxIntervalKm: 10000),
      MaintenanceSchedule('Front chainrings', intervalKm: 10000, maxIntervalKm: 15000),
      MaintenanceSchedule('Tires & inner tubes - age replacement', intervalMonths: 36, maxIntervalMonths: 60),
    ];
  }
}
