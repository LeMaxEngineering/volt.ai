import 'dart:convert';
import 'dart:developer' as dev;
import 'package:flutter/services.dart';

import '../core/constants.dart';

class NECCalculator {
  static Map<String, dynamic>? _table430_250;
  static Map<String, dynamic>? _table310_16;
  static Map<String, dynamic>? _table250_122;
  static Map<String, dynamic>? _feederDemandFactors;

  static const Map<String, double> _awgCircularMils = {
    '14': 4110,
    '12': 6530,
    '10': 10380,
    '8': 16510,
    '6': 26240,
    '4': 41740,
    '3': 52620,
    '2': 66360,
    '1': 83690,
    '1/0': 105600,
    '2/0': 133100,
    '3/0': 167800,
    '4/0': 211600,
    '250': 250000,
    '300': 300000,
    '350': 350000,
    '400': 400000,
    '500': 500000,
    '600': 600000,
    '750': 750000,
    '1000': 1000000,
  };

  static Future<void> loadTables() async {
    try {
      // Try loading from assets (mobile/desktop path)
      final table430 = await rootBundle.loadString(
        'assets/data/table_430_250.json',
      );
      _table430_250 = json.decode(table430);
      dev.log('✓ Loaded table_430_250.json', name: 'NECCalculator');
    } catch (e) {
      dev.log(
        '✗ Failed to load table_430_250.json',
        error: e,
        name: 'NECCalculator',
      );
      _table430_250 = null;
    }

    try {
      final table310 = await rootBundle.loadString(
        'assets/data/table_310_16.json',
      );
      _table310_16 = json.decode(table310);
      dev.log('✓ Loaded table_310_16.json', name: 'NECCalculator');
    } catch (e) {
      dev.log(
        '✗ Failed to load table_310_16.json',
        error: e,
        name: 'NECCalculator',
      );
      _table310_16 = null;
    }

    try {
      final table250 = await rootBundle.loadString(
        'assets/data/table_250_122.json',
      );
      _table250_122 = json.decode(table250);
      dev.log('✓ Loaded table_250_122.json', name: 'NECCalculator');
    } catch (e) {
      dev.log(
        '✗ Failed to load table_250_122.json',
        error: e,
        name: 'NECCalculator',
      );
      _table250_122 = null;
    }

    try {
      final feederFactors = await rootBundle.loadString(
        'assets/data/feeder_demand_factors.json',
      );
      _feederDemandFactors = json.decode(feederFactors);
      dev.log('✓ Loaded feeder_demand_factors.json', name: 'NECCalculator');
    } catch (e) {
      dev.log(
        '✗ Failed to load feeder_demand_factors.json',
        error: e,
        name: 'NECCalculator',
      );
      _feederDemandFactors = null;
    }

    // If any tables failed to load, use embedded data
    if (_table430_250 == null ||
        _table310_16 == null ||
        _table250_122 == null ||
        _feederDemandFactors == null) {
      dev.log('Loading embedded tables as fallback...', name: 'NECCalculator');
      _loadEmbeddedTables();
    }

    _feederDemandFactors ??= _defaultFeederDemandFactors();
  }

  static void _loadEmbeddedTables() {
    // Table 430.250 - Full-Load Current, Three-Phase AC Motors (Amperes)
    _table430_250 = {
      "description": "Table 430.250 - FLC Three-Phase AC Motors",
      "460V": {
        "0.5": 1.1,
        "0.75": 1.6,
        "1": 2.1,
        "1.5": 3.0,
        "2": 3.4,
        "3": 4.8,
        "5": 7.6,
        "7.5": 11.0,
        "10": 14.0,
        "15": 21.0,
        "20": 27.0,
        "25": 34.0,
        "30": 40.0,
        "40": 52.0,
        "50": 65.0,
        "60": 77.0,
        "75": 96.0,
        "100": 124.0,
        "125": 156.0,
        "150": 180.0,
        "200": 240.0,
      },
      "230V": {
        "0.5": 2.2,
        "0.75": 3.2,
        "1": 4.2,
        "1.5": 6.0,
        "2": 6.8,
        "3": 9.6,
        "5": 15.2,
        "7.5": 22.0,
        "10": 28.0,
        "15": 42.0,
        "20": 54.0,
        "25": 68.0,
        "30": 80.0,
        "40": 104.0,
        "50": 130.0,
        "60": 154.0,
        "75": 192.0,
        "100": 248.0,
        "125": 312.0,
        "150": 360.0,
        "200": 480.0,
      },
      "208V": {
        "0.5": 2.4,
        "0.75": 3.5,
        "1": 4.6,
        "1.5": 6.6,
        "2": 7.5,
        "3": 10.6,
        "5": 16.7,
        "7.5": 24.2,
        "10": 30.8,
        "15": 46.2,
        "20": 59.4,
        "25": 74.8,
        "30": 88.0,
        "40": 114.0,
        "50": 143.0,
        "60": 169.0,
        "75": 211.0,
        "100": 273.0,
        "125": 343.0,
        "150": 396.0,
        "200": 528.0,
      },
      "575V": {
        "0.5": 0.9,
        "0.75": 1.3,
        "1": 1.7,
        "1.5": 2.4,
        "2": 2.7,
        "3": 3.9,
        "5": 6.1,
        "7.5": 9.0,
        "10": 11.0,
        "15": 17.0,
        "20": 22.0,
        "25": 27.0,
        "30": 32.0,
        "40": 41.0,
        "50": 52.0,
        "60": 62.0,
        "75": 77.0,
        "100": 99.0,
        "125": 125.0,
        "150": 144.0,
        "200": 192.0,
      },
    };

    // Table 310.16 - Ampacities of Insulated Conductors (Copper)
    _table310_16 = {
      "description": "Table 310.16 - Ampacities Copper Conductors",
      "copper": {
        "14": {"60C": 15, "75C": 20, "90C": 25},
        "12": {"60C": 20, "75C": 25, "90C": 30},
        "10": {"60C": 30, "75C": 35, "90C": 40},
        "8": {"60C": 40, "75C": 50, "90C": 55},
        "6": {"60C": 55, "75C": 65, "90C": 75},
        "4": {"60C": 70, "75C": 85, "90C": 95},
        "3": {"60C": 85, "75C": 100, "90C": 115},
        "2": {"60C": 95, "75C": 115, "90C": 130},
        "1": {"60C": 110, "75C": 130, "90C": 145},
        "1/0": {"60C": 125, "75C": 150, "90C": 170},
        "2/0": {"60C": 145, "75C": 175, "90C": 195},
        "3/0": {"60C": 165, "75C": 200, "90C": 225},
        "4/0": {"60C": 195, "75C": 230, "90C": 260},
        "250": {"60C": 215, "75C": 255, "90C": 290},
        "300": {"60C": 240, "75C": 285, "90C": 320},
        "350": {"60C": 260, "75C": 310, "90C": 350},
        "400": {"60C": 280, "75C": 335, "90C": 380},
        "500": {"60C": 320, "75C": 380, "90C": 430},
      },
      "aluminum": {
        "12": {"60C": 15, "75C": 20, "90C": 25},
        "10": {"60C": 25, "75C": 30, "90C": 35},
        "8": {"60C": 35, "75C": 40, "90C": 45},
        "6": {"60C": 40, "75C": 50, "90C": 55},
        "4": {"60C": 55, "75C": 65, "90C": 75},
        "3": {"60C": 65, "75C": 75, "90C": 85},
        "2": {"60C": 75, "75C": 90, "90C": 100},
        "1": {"60C": 85, "75C": 100, "90C": 115},
        "1/0": {"60C": 100, "75C": 120, "90C": 135},
        "2/0": {"60C": 115, "75C": 135, "90C": 150},
        "3/0": {"60C": 130, "75C": 155, "90C": 175},
        "4/0": {"60C": 150, "75C": 180, "90C": 205},
        "250": {"60C": 170, "75C": 205, "90C": 230},
        "300": {"60C": 190, "75C": 230, "90C": 260},
        "350": {"60C": 210, "75C": 250, "90C": 280},
        "400": {"60C": 225, "75C": 270, "90C": 305},
        "500": {"60C": 260, "75C": 310, "90C": 350},
      },
    };

    // Table 250.122 - Minimum Size Equipment Grounding Conductors
    _table250_122 = {
      "description": "Table 250.122 - EGC Sizing",
      "copper": {
        "15": "14",
        "20": "12",
        "30": "10",
        "40": "10",
        "60": "10",
        "100": "8",
        "200": "6",
        "300": "4",
        "400": "3",
        "500": "2",
        "600": "1",
        "800": "1/0",
        "1000": "2/0",
        "1200": "3/0",
        "1600": "4/0",
        "2000": "250",
        "2500": "350",
        "3000": "400",
        "4000": "500",
        "5000": "700",
        "6000": "800",
      },
      "aluminum": {
        "15": "12",
        "20": "10",
        "30": "8",
        "40": "8",
        "60": "8",
        "100": "6",
        "200": "4",
        "300": "2",
        "400": "1",
        "500": "1/0",
        "600": "2/0",
        "800": "3/0",
        "1000": "4/0",
        "1200": "250",
        "1600": "350",
        "2000": "400",
        "2500": "500",
        "3000": "600",
        "4000": "750",
        "5000": "1000",
        "6000": "1200",
      },
    };

    _feederDemandFactors ??= _defaultFeederDemandFactors();
  }

  static Map<String, dynamic> _defaultFeederDemandFactors() {
    return {
      'description': 'Article 215/220 demand and diversity factors',
      'defaults': {'continuous_multiplier': 1.25},
      'categories': {
        'general': [
          {'max_kva': 50, 'factor': 1.0},
          {'max_kva': 100, 'factor': 0.9},
          {'max_kva': 500, 'factor': 0.85},
          {'max_kva': 1000, 'factor': 0.8},
          {'max_kva': 999999, 'factor': 0.75},
        ],
        'dwelling': [
          {'max_kva': 10, 'factor': 1.0},
          {'max_kva': 35, 'factor': 0.9},
          {'max_kva': 120, 'factor': 0.8},
          {'max_kva': 999999, 'factor': 0.7},
        ],
        'lighting': [
          {'max_kva': 20, 'factor': 1.25},
          {'max_kva': 50, 'factor': 1.15},
          {'max_kva': 100, 'factor': 1.05},
          {'max_kva': 999999, 'factor': 1.0},
        ],
      },
    };
  }

  // Get Full Load Current from Table 430.250
  static double? getFLC(double hp, int voltage, int phase) {
    if (_table430_250 == null) _loadEmbeddedTables();

    // Normalize voltage to table values
    String voltageKey;
    if (voltage >= 440 && voltage <= 480) {
      voltageKey = "460V";
    } else if (voltage >= 200 && voltage <= 215) {
      voltageKey = "208V";
    } else if (voltage >= 220 && voltage <= 240) {
      voltageKey = "230V";
    } else if (voltage >= 550 && voltage <= 600) {
      voltageKey = "575V";
    } else {
      voltageKey = "${voltage}V";
    }

    final voltageTable = _table430_250?[voltageKey];
    if (voltageTable == null) return null;

    final hpKey = hp.toString().replaceAll('.0', '');
    final flc = voltageTable[hpKey];

    return flc?.toDouble();
  }

  // Calculate required ampacity (125% of FLC per Art. 430.22)
  static double calculateRequiredAmpacity(double flc) {
    return flc * 1.25;
  }

  // Calculate breaker size (250% of FLC per Art. 430.52 for inverse time)
  static int calculateBreakerSize(double flc) {
    final calculated = flc * 2.5;
    // Round up to standard sizes per Art. 240.6
    final standardSizes = [
      15,
      20,
      25,
      30,
      35,
      40,
      45,
      50,
      60,
      70,
      80,
      90,
      100,
      110,
      125,
      150,
      175,
      200,
      225,
      250,
      300,
      350,
      400,
      450,
      500,
      600,
      700,
      800,
    ];

    for (final size in standardSizes) {
      if (size >= calculated) return size;
    }
    return standardSizes.last;
  }

  // Get wire size from Table 310.16
  static String? getWireSize(
    double requiredAmpacity,
    String material, {
    String tempRating = "75C",
  }) {
    if (_table310_16 == null) _loadEmbeddedTables();

    final materialKey = material.toLowerCase().contains('copper')
        ? 'copper'
        : 'aluminum';
    final conductorTable = _table310_16?[materialKey] as Map<String, dynamic>?;

    if (conductorTable == null) return null;

    // Wire sizes in order from smallest to largest
    final wireSizes = [
      '14',
      '12',
      '10',
      '8',
      '6',
      '4',
      '3',
      '2',
      '1',
      '1/0',
      '2/0',
      '3/0',
      '4/0',
      '250',
      '300',
      '350',
      '400',
      '500',
    ];

    for (final size in wireSizes) {
      final ampacity = conductorTable[size]?[tempRating];
      if (ampacity != null && ampacity >= requiredAmpacity) {
        return size;
      }
    }

    return '500'; // Largest available
  }

  // Get ground wire size from Table 250.122
  static String? getGroundWireSize(int breakerSize, String material) {
    if (_table250_122 == null) _loadEmbeddedTables();

    final materialKey = material.toLowerCase().contains('copper')
        ? 'copper'
        : 'aluminum';
    final groundTable = _table250_122?[materialKey] as Map<String, dynamic>?;

    if (groundTable == null) return null;

    // Find the appropriate ground wire size
    final breakerSizes = [
      15,
      20,
      30,
      40,
      60,
      100,
      200,
      300,
      400,
      500,
      600,
      800,
      1000,
    ];

    for (final size in breakerSizes) {
      if (size >= breakerSize) {
        return groundTable[size.toString()];
      }
    }

    return groundTable['100']; // Default
  }

  // Get conduit size based on wire count and size
  static String getConduitSize(
    String wireSize,
    int wireCount,
    String conduitType,
  ) {
    // Simplified conduit sizing based on common configurations
    // In production, this would use Chapter 9 tables
    final Map<String, String> conduitSizes = {
      '14': '1/2"',
      '12': '1/2"',
      '10': '1/2"',
      '8': '3/4"',
      '6': '1"',
      '4': '1"',
      '3': '1-1/4"',
      '2': '1-1/4"',
      '1': '1-1/2"',
      '1/0': '1-1/2"',
      '2/0': '2"',
      '3/0': '2"',
      '4/0': '2-1/2"',
      '250': '2-1/2"',
      '300': '3"',
      '350': '3"',
      '400': '3"',
      '500': '3-1/2"',
    };

    return conduitSizes[wireSize] ?? '1"';
  }

  // Complete motor calculation
  static Map<String, dynamic> calculateMotorCircuit({
    required double hp,
    required int voltage,
    required int phase,
    required String material,
    String insulationType = 'THHN',
    String conduitType = 'EMT',
  }) {
    final flc = getFLC(hp, voltage, phase);

    if (flc == null) {
      return {'error': 'No FLC found for the given parameters'};
    }

    final requiredAmpacity = calculateRequiredAmpacity(flc);
    final breakerSize = calculateBreakerSize(flc);
    final wireSize = getWireSize(requiredAmpacity, material);
    final groundWire = getGroundWireSize(breakerSize, material);
    final conduitSize = getConduitSize(wireSize ?? '8', 3, conduitType);

    final materialAbbr = material.toLowerCase().contains('copper')
        ? 'Cu'
        : 'Al';

    return {
      'flc': flc,
      'required_ampacity': requiredAmpacity,
      'wire_size': '$wireSize AWG $insulationType $materialAbbr',
      'breaker_size': '${breakerSize}A',
      'conduit_size': '$conduitSize $conduitType',
      'ground_wire': '$groundWire AWG $materialAbbr',
      'calculations': {
        'flc_source': 'Table 430.250',
        'ampacity_factor': '125% (Art. 430.22)',
        'breaker_factor': '250% (Art. 430.52)',
        'wire_source': 'Table 310.16 (75°C)',
        'ground_source': 'Table 250.122',
      },
    };
  }

  // Get Feeder Demand Factor
  static double getFeederDemandFactor(double loadKva, String category) {
    if (_feederDemandFactors == null) _loadEmbeddedTables();

    final categories =
        _feederDemandFactors?['categories'] as Map<String, dynamic>?;
    if (categories == null || !categories.containsKey(category)) return 1.0;

    final rules = categories[category] as List<dynamic>;
    for (final rule in rules) {
      if (loadKva <= (rule['max_kva'] as num).toDouble()) {
        return (rule['factor'] as num).toDouble();
      }
    }
    return 1.0; // Fallback
  }

  // Complete Feeder Calculation
  static Map<String, dynamic> calculateFeederCircuit({
    required double loadKva,
    required int voltage,
    required int phase,
    required String material,
    required bool isContinuous,
    String demandCategory = 'general',
    String insulationType = 'THHN',
    String conduitType = 'EMT',
  }) {
    // 1. Base Ampacity
    final phaseFactor = phase == 3 ? 1.732 : 1.0;
    final baseAmps = (loadKva * 1000) / (voltage * phaseFactor);

    // 2. Demand Factor
    final demandFactor = getFeederDemandFactor(loadKva, demandCategory);
    final demandAmps = baseAmps * demandFactor;

    // 3. Continuous Load Multiplier (125% per Art 215.2)
    final continuousMultiplier = isContinuous
        ? ((_feederDemandFactors?['defaults']?['continuous_multiplier'] as num?)
                  ?.toDouble() ??
              1.25)
        : 1.0;
    final requiredAmpacity = demandAmps * continuousMultiplier;

    // 4. Component Sizing
    // Feeder OCPD is usually sized at 100% of non-continuous + 125% of continuous.
    // We pick the next standard size >= requiredAmpacity (Art 240.6).
    int feederBreakerSize = 15;
    final standardSizes = [
      15,
      20,
      25,
      30,
      35,
      40,
      45,
      50,
      60,
      70,
      80,
      90,
      100,
      110,
      125,
      150,
      175,
      200,
      225,
      250,
      300,
      350,
      400,
      450,
      500,
      600,
      700,
      800,
      1000,
      1200,
    ];
    for (final size in standardSizes) {
      if (size >= requiredAmpacity) {
        feederBreakerSize = size;
        break;
      }
    }
    if (requiredAmpacity > standardSizes.last) {
      feederBreakerSize = standardSizes.last;
    }

    // Conductor Sizing
    final wireSize = getWireSize(requiredAmpacity, material);
    final groundWire = getGroundWireSize(feederBreakerSize, material);

    // Wire Count & Neutral Logic
    // 3-Phase: 3 Hots + 1 Neutral (often same size as hot for feeders, or calculated per 220.61) + 1 Ground = 5 wires
    // 1-Phase (120V): 1 Hot + 1 Neutral + 1 Ground = 3 wires
    // 1-Phase (240V/208V): 2 Hots + 1 Neutral + 1 Ground = 4 wires
    int wireCount;
    String conductorConfig;

    if (phase == 3) {
      wireCount = 5;
      conductorConfig = '3 Hots, 1 Neutral, 1 Ground';
    } else {
      if (voltage <= 120) {
        wireCount = 3;
        conductorConfig = '1 Hot, 1 Neutral, 1 Ground';
      } else {
        wireCount = 4;
        conductorConfig = '2 Hots, 1 Neutral, 1 Ground';
      }
    }

    final conduitSize = getConduitSize(wireSize ?? '8', wireCount, conduitType);

    final materialAbbr = material.toLowerCase().contains('copper')
        ? 'Cu'
        : 'Al';

    return {
      'base_amps': baseAmps,
      'demand_factor': demandFactor,
      'required_ampacity': requiredAmpacity,
      'wire_size': '$wireSize AWG $insulationType $materialAbbr',
      'neutral_size':
          '$wireSize AWG $insulationType $materialAbbr', // Defaulting neutral to same size as ungrounded conductors
      'breaker_size': '${feederBreakerSize}A',
      'conduit_size': '$conduitSize $conduitType',
      'ground_wire': '$groundWire AWG $materialAbbr',
      'conductor_config': conductorConfig,
      'calculations': {
        'base_load':
            '${baseAmps.toStringAsFixed(1)}A (${loadKva}kVA @ ${voltage}V)',
        'demand_load':
            '${demandAmps.toStringAsFixed(1)}A (Factor: $demandFactor)',
        'ampacity_req':
            '${requiredAmpacity.toStringAsFixed(1)}A (${isContinuous ? '125% Cont.' : '100% Non-cont.'})',
        'wire_source': 'Table 310.16 (75°C)',
        'breaker_source': 'Art. 240.6 Next Size Up',
        'ground_source': 'Table 250.122',
        'configuration': '$wireCount wires total ($conductorConfig)',
      },
    };
  }

  static Map<String, dynamic> calculateVoltageDrop({
    required double loadValue,
    required String loadType,
    required int voltage,
    required int phase,
    required double length,
    required bool lengthInMeters,
    required String material,
    required String insulationType,
    required String conduitType,
    String? conductorSize,
    bool autoSize = false,
    double allowablePercent = 3.0,
    double powerFactor = 0.9,
    double efficiency = 0.95,
  }) {
    final loadCurrent = _resolveLoadCurrent(
      loadValue: loadValue,
      loadType: loadType,
      voltage: voltage,
      phase: phase,
      powerFactor: powerFactor,
      efficiency: efficiency,
    );

    if (loadCurrent <= 0) {
      return {'error': 'Unable to resolve load current for the provided data'};
    }

    final double lengthFeet = lengthInMeters ? length * 3.28084 : length;
    final double kFactor = material.toLowerCase().contains('al') ? 21.2 : 12.9;
    final bool isThreePhase = phase == 3;
    final double allowable = allowablePercent > 0 ? allowablePercent : 3.0;

    Map<String, dynamic> evaluateSize(String awg) {
      final cmil = _awgCircularMils[awg];
      if (cmil == null) {
        return {
          'size': awg,
          'cmil': 0.0,
          'voltage_drop': 0.0,
          'percent': 100.0,
        };
      }

      final double multiplier = isThreePhase ? 1.732 : 2.0;
      final double dropVolts =
          (multiplier * kFactor * loadCurrent * lengthFeet) / cmil;
      final double percent = (dropVolts / voltage) * 100;
      return {
        'size': awg,
        'cmil': cmil,
        'voltage_drop': dropVolts,
        'percent': percent,
      };
    }

    final evaluation = <Map<String, dynamic>>[];
    String selectedSize = conductorSize ?? AppConstants.awgSizes.first;
    Map<String, dynamic>? selectedResult;

    Iterable<String> orderedSizes = AppConstants.awgSizes;
    if (!autoSize && conductorSize != null) {
      orderedSizes = [conductorSize];
    }

    for (final size in orderedSizes) {
      final result = evaluateSize(size);
      evaluation.add(result);

      if (autoSize || conductorSize == null) {
        if (result['percent'] != null && result['percent'] <= allowable) {
          selectedSize = size;
          selectedResult = result;
          break;
        } else {
          selectedResult ??= result;
          selectedSize = size;
        }
      } else {
        selectedResult = result;
      }
    }

    selectedResult ??= evaluation.isNotEmpty
        ? evaluation.last
        : evaluateSize(conductorSize ?? AppConstants.awgSizes.last);

    final double dropVolts = (selectedResult['voltage_drop'] as num).toDouble();
    final double dropPercent = (selectedResult['percent'] as num).toDouble();
    final double loadVoltage = (voltage - dropVolts)
        .clamp(0, voltage)
        .toDouble();
    final bool isCompliant = dropPercent <= allowable;

    final String materialAbbr = material.toLowerCase().contains('al')
        ? 'Al'
        : 'Cu';

    return {
      'calculation_type': 'voltage_drop',
      'wire_size': '$selectedSize $materialAbbr',
      'recommended_size': autoSize ? '$selectedSize $materialAbbr' : null,
      'conductor_config': phase == 3
          ? '3 Hots + 1 Neutral + 1 Ground'
          : '2 Conductors + Ground',
      'material': material,
      'insulation_type': insulationType,
      'conduit_type': conduitType,
      'load_current': loadCurrent,
      'length_feet': lengthFeet,
      'length_display': lengthInMeters
          ? '${length.toStringAsFixed(1)} m'
          : '${length.toStringAsFixed(1)} ft',
      'voltage_drop_volts': dropVolts,
      'voltage_drop_percent': dropPercent,
      'allowable_percent': allowable,
      'load_voltage': loadVoltage,
      'supply_voltage': voltage,
      'status': isCompliant ? 'PASS' : 'FAIL',
      'status_color': isCompliant ? 'green' : 'orange',
      'k_factor': kFactor,
      'calculation_mode': autoSize ? 'autosize' : 'evaluation',
      'evaluation_table': evaluation,
      'calculations': {
        'formula': isThreePhase
            ? 'VD = √3 × K × I × L / CM'
            : 'VD = 2 × K × I × L / CM',
        'k_factor': '$kFactor (Ω·cmil/ft)',
        'length_feet': lengthFeet.toStringAsFixed(2),
        'power_factor': powerFactor.toStringAsFixed(2),
        'efficiency': efficiency.toStringAsFixed(2),
        'allowable_percent': '$allowable%',
      },
    };
  }

  static double _resolveLoadCurrent({
    required double loadValue,
    required String loadType,
    required int voltage,
    required int phase,
    required double powerFactor,
    required double efficiency,
  }) {
    final bool isThreePhase = phase == 3;
    final double pf = powerFactor <= 0 ? 0.9 : powerFactor;
    final double eff = efficiency <= 0 ? 0.95 : efficiency;
    final double baseDivisor = isThreePhase
        ? 1.732 * voltage
        : voltage.toDouble();

    switch (loadType) {
      case 'current':
        return loadValue;
      case 'kva':
        return (loadValue * 1000) / baseDivisor;
      case 'kw':
        return (loadValue * 1000) / (baseDivisor * pf);
      case 'hp':
        final double watts = loadValue * 746;
        return watts / (baseDivisor * pf * eff);
      default:
        return loadValue;
      }
    }
}
