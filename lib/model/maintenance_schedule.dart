import 'vehicle_type.dart';

enum MaintenanceStatus { ok, dueSoon, overdue }

class MaintenanceSchedule {
  final String taskName;
  final int? intervalKilometers;
  final int? maxIntervalKilometers;
  final int? intervalMonths;
  final int? maxIntervalMonths;

  MaintenanceSchedule(
    this.taskName, {
    this.intervalKilometers,
    this.maxIntervalKilometers,
    this.intervalMonths,
    this.maxIntervalMonths,
  }) {
    if (taskName.trim().isEmpty) throw ArgumentError('Task name is required');
    if ((intervalKilometers ?? 0) <= 0 && (intervalMonths ?? 0) <= 0) {
      throw ArgumentError('Set a positive interval in kilometers or months');
    }
    if (maxIntervalKilometers != null &&
        (intervalKilometers == null ||
            maxIntervalKilometers! < intervalKilometers!)) {
      throw ArgumentError(
        'Maximum kilometer interval must not be lower than minimum',
      );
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
        MaintenanceSchedule(
          'Drive chain',
          intervalKilometers: 500,
          maxIntervalKilometers: 1000,
        ),
        MaintenanceSchedule(
          'Tire pressure & tread check',
          intervalKilometers: 500,
          maxIntervalKilometers: 1000,
        ),
        MaintenanceSchedule(
          'Break-in engine oil & oil filter',
          intervalKilometers: 1000,
        ),
        MaintenanceSchedule(
          'Engine air filter - foam/cotton',
          intervalKilometers: 3000,
          maxIntervalKilometers: 5000,
        ),
        MaintenanceSchedule(
          'Engine oil & oil filter',
          intervalKilometers: 3000,
          maxIntervalKilometers: 6000,
        ),
        MaintenanceSchedule(
          'Clutch & throttle cables - lubrication',
          intervalKilometers: 5000,
        ),
        MaintenanceSchedule(
          'Wheel spokes',
          intervalKilometers: 5000,
          maxIntervalKilometers: 10000,
        ),
        MaintenanceSchedule(
          'Pivot bolts',
          intervalKilometers: 6000,
          maxIntervalKilometers: 10000,
        ),
        MaintenanceSchedule(
          'Oil strainer / mesh screen',
          intervalKilometers: 6000,
          maxIntervalKilometers: 12000,
        ),
        MaintenanceSchedule(
          'Front & rear tires',
          intervalKilometers: 8000,
          maxIntervalKilometers: 15000,
        ),
        MaintenanceSchedule(
          'Inner tubes & rim strips',
          intervalKilometers: 8000,
          maxIntervalKilometers: 15000,
        ),
        MaintenanceSchedule(
          'Copper/nickel spark plug',
          intervalKilometers: 10000,
          maxIntervalKilometers: 12000,
        ),
        MaintenanceSchedule(
          'Brake pads',
          intervalKilometers: 10000,
          maxIntervalKilometers: 20000,
        ),
        MaintenanceSchedule(
          'Valve clearances - air-cooled engine',
          intervalKilometers: 12000,
          maxIntervalKilometers: 16000,
        ),
        MaintenanceSchedule(
          'Paper air filter',
          intervalKilometers: 12000,
          maxIntervalKilometers: 20000,
        ),
        MaintenanceSchedule(
          'Steering head & swingarm/linkage bearings',
          intervalKilometers: 15000,
          maxIntervalKilometers: 20000,
        ),
        MaintenanceSchedule(
          'Front fork oil',
          intervalKilometers: 15000,
          maxIntervalKilometers: 25000,
        ),
        MaintenanceSchedule(
          'Fork seals & dust wipers',
          intervalKilometers: 15000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Clutch & throttle cables - replacement',
          intervalKilometers: 20000,
        ),
        MaintenanceSchedule(
          'Drive chain & sprockets',
          intervalKilometers: 20000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Chain slider / guide',
          intervalKilometers: 20000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Brake fluid & hydraulic clutch fluid',
          intervalKilometers: 20000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Iridium spark plug',
          intervalKilometers: 20000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Wheel bearings & dust seals',
          intervalKilometers: 20000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Handgrips & footpeg rubbers',
          intervalKilometers: 20000,
          maxIntervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Fuel filter',
          intervalKilometers: 20000,
          maxIntervalKilometers: 40000,
        ),
        MaintenanceSchedule(
          'Valve clearances - liquid-cooled engine',
          intervalKilometers: 24000,
          maxIntervalKilometers: 40000,
        ),
        MaintenanceSchedule(
          'Cush drive rubbers',
          intervalKilometers: 25000,
          maxIntervalKilometers: 40000,
        ),
        MaintenanceSchedule(
          'Steering head bearings - replacement',
          intervalKilometers: 30000,
        ),
        MaintenanceSchedule(
          'Engine coolant',
          intervalKilometers: 30000,
          maxIntervalKilometers: 40000,
        ),
        MaintenanceSchedule(
          'Fuel hoses & vacuum lines',
          intervalKilometers: 30000,
          maxIntervalKilometers: 40000,
        ),
        MaintenanceSchedule(
          'Rear shock absorber',
          intervalKilometers: 30000,
          maxIntervalKilometers: 50000,
        ),
        MaintenanceSchedule(
          'Clutch friction & steel plates',
          intervalKilometers: 30000,
          maxIntervalKilometers: 60000,
        ),
        MaintenanceSchedule(
          'Rubber brake hoses & caliper/master cylinder seals',
          intervalKilometers: 40000,
          maxIntervalKilometers: 50000,
        ),
        MaintenanceSchedule(
          'Radiator hoses',
          intervalKilometers: 40000,
          maxIntervalKilometers: 50000,
        ),
        MaintenanceSchedule(
          'Brake rotors / discs',
          intervalKilometers: 40000,
          maxIntervalKilometers: 60000,
        ),
        MaintenanceSchedule(
          'Timing chain & tensioner',
          intervalKilometers: 50000,
          maxIntervalKilometers: 80000,
        ),
        MaintenanceSchedule(
          'Piston rings & top-end gaskets',
          intervalKilometers: 50000,
          maxIntervalKilometers: 100000,
        ),
        MaintenanceSchedule(
          'Battery',
          intervalMonths: 24,
          maxIntervalMonths: 48,
        ),
        MaintenanceSchedule(
          'Tires - age replacement',
          intervalMonths: 60,
          maxIntervalMonths: 72,
        ),
      ];
    }

    return [
      MaintenanceSchedule(
        'Tire air pressure',
        intervalKilometers: 50,
        maxIntervalKilometers: 100,
      ),
      MaintenanceSchedule(
        'Chain - wipe & lube',
        intervalKilometers: 150,
        maxIntervalKilometers: 300,
      ),
      MaintenanceSchedule(
        'Bolt & axle check',
        intervalKilometers: 500,
        maxIntervalKilometers: 1000,
      ),
      MaintenanceSchedule(
        'Wheel trueness & spoke tension',
        intervalKilometers: 500,
        maxIntervalKilometers: 1000,
      ),
      MaintenanceSchedule(
        'Tubeless tire sealant',
        intervalKilometers: 1000,
        maxIntervalKilometers: 2000,
        intervalMonths: 3,
        maxIntervalMonths: 6,
      ),
      MaintenanceSchedule(
        'Brake pads',
        intervalKilometers: 1500,
        maxIntervalKilometers: 3000,
      ),
      MaintenanceSchedule(
        'Derailleur & brake cable tension',
        intervalKilometers: 1500,
        maxIntervalKilometers: 3000,
      ),
      MaintenanceSchedule(
        'Front suspension lower-leg service',
        intervalKilometers: 2000,
        maxIntervalKilometers: 3000,
      ),
      MaintenanceSchedule(
        'Chain stretch check',
        intervalKilometers: 2000,
        maxIntervalKilometers: 4000,
      ),
      MaintenanceSchedule(
        'Rear tire',
        intervalKilometers: 3000,
        maxIntervalKilometers: 5000,
      ),
      MaintenanceSchedule(
        'Handlebar tape or grips',
        intervalKilometers: 3000,
        maxIntervalKilometers: 5000,
      ),
      MaintenanceSchedule(
        'Hydraulic disc brake fluid',
        intervalKilometers: 3000,
        maxIntervalKilometers: 6000,
        intervalMonths: 12,
        maxIntervalMonths: 24,
      ),
      MaintenanceSchedule(
        'Shift & brake cables and housing',
        intervalKilometers: 4000,
        maxIntervalKilometers: 6000,
      ),
      MaintenanceSchedule(
        'Front tire',
        intervalKilometers: 4000,
        maxIntervalKilometers: 8000,
      ),
      MaintenanceSchedule(
        'Rear suspension air-can service',
        intervalKilometers: 5000,
        maxIntervalKilometers: 8000,
      ),
      MaintenanceSchedule(
        'Cassette / rear sprockets',
        intervalKilometers: 5000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Headset bearings',
        intervalKilometers: 5000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Bottom bracket bearings',
        intervalKilometers: 5000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Wheel hub bearings & freehub',
        intervalKilometers: 5000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Pedal bearings & cleats',
        intervalKilometers: 5000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Brake rotors',
        intervalKilometers: 6000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Derailleur pulleys',
        intervalKilometers: 6000,
        maxIntervalKilometers: 10000,
      ),
      MaintenanceSchedule(
        'Front chainrings',
        intervalKilometers: 10000,
        maxIntervalKilometers: 15000,
      ),
      MaintenanceSchedule(
        'Tires & inner tubes - age replacement',
        intervalMonths: 36,
        maxIntervalMonths: 60,
      ),
    ];
  }
}
