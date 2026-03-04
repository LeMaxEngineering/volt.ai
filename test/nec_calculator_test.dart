import 'package:flutter_test/flutter_test.dart';
import 'package:volt_ai/utils/nec_calculator.dart';

void main() {
  group('NECCalculator - Motor Circuit Calculations', () {
    test('Calculate 10 HP 3-phase 460V motor circuit', () {
      final result = NECCalculator.calculateMotorCircuit(
        hp: 10,
        voltage: 460,
        phase: 3,
        material: 'Copper (Cu)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result['flc'], isNotNull);
      expect(result['required_ampacity'], isNotNull);
      expect(result['breaker_size'], isNotNull);
      expect(result['wire_size'], isNotNull);
      expect(result['ground_wire'], isNotNull);
      expect(result['conduit_size'], isNotNull);
    });

    test('Calculate 5 HP 1-phase 230V motor circuit', () {
      final result = NECCalculator.calculateMotorCircuit(
        hp: 5,
        voltage: 230,
        phase: 1,
        material: 'Copper (Cu)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result['flc'], isNotNull);
      expect(result['required_ampacity'], isNotNull);
      expect(result['breaker_size'], isNotNull);
    });

    test('Aluminum conductor sizing', () {
      final copperResult = NECCalculator.calculateMotorCircuit(
        hp: 10,
        voltage: 460,
        phase: 3,
        material: 'Copper (Cu)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      final aluminumResult = NECCalculator.calculateMotorCircuit(
        hp: 10,
        voltage: 460,
        phase: 3,
        material: 'Aluminum (Al)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      // Both should return valid results
      expect(copperResult['wire_size'], isNotNull);
      expect(aluminumResult['wire_size'], isNotNull);
    });
  });

  group('NECCalculator - Feeder Circuit Calculations', () {
    test('Calculate feeder circuit', () {
      final result = NECCalculator.calculateFeederCircuit(
        loadKva: 100,
        voltage: 480,
        phase: 3,
        material: 'Copper (Cu)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result['required_ampacity'], isNotNull);
      expect(result['ocpd_size'], isNotNull);
      expect(result['wire_size'], isNotNull);
      expect(result['neutral_size'], isNotNull);
      expect(result['ground_wire'], isNotNull);
    });
  });

  group('NECCalculator - Voltage Drop Calculations', () {
    test('Calculate voltage drop for circuit', () {
      final result = NECCalculator.calculateVoltageDrop(
        loadValue: 100,
        loadType: 'Amps',
        voltage: 480,
        phase: 3,
        lengthInMeters: 60,
        material: 'Copper (Cu)',
        wireSize: '1/0',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result['voltage_drop'], isNotNull);
      expect(result['voltage_drop_percent'], isNotNull);
    });
  });

  group('NECCalculator - Basic Functionality', () {
    test('Motor circuit returns all required fields', () {
      final result = NECCalculator.calculateMotorCircuit(
        hp: 10,
        voltage: 460,
        phase: 3,
        material: 'Copper (Cu)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result.containsKey('flc'), true);
      expect(result.containsKey('required_ampacity'), true);
      expect(result.containsKey('breaker_size'), true);
      expect(result.containsKey('wire_size'), true);
      expect(result.containsKey('ground_wire'), true);
      expect(result.containsKey('conduit_size'), true);
    });

    test('Feeder circuit returns all required fields', () {
      final result = NECCalculator.calculateFeederCircuit(
        loadKva: 50,
        voltage: 208,
        phase: 3,
        material: 'Copper (Cu)',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result.containsKey('required_ampacity'), true);
      expect(result.containsKey('ocpd_size'), true);
      expect(result.containsKey('wire_size'), true);
      expect(result.containsKey('neutral_size'), true);
      expect(result.containsKey('ground_wire'), true);
    });
  });

  group('NECCalculator - Edge Cases', () {
    test('Handle invalid HP value', () {
      expect(
        () => NECCalculator.calculateMotorCircuit(
          hp: 0,
          voltage: 460,
          phase: 3,
          material: 'Copper (Cu)',
          insulationType: 'THHN',
          conduitType: 'EMT',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('Handle invalid voltage', () {
      expect(
        () => NECCalculator.calculateMotorCircuit(
          hp: 10,
          voltage: 999,
          phase: 3,
          material: 'Copper (Cu)',
          insulationType: 'THHN',
          conduitType: 'EMT',
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('Handle zero length in voltage drop', () {
      final result = NECCalculator.calculateVoltageDrop(
        loadValue: 100,
        loadType: 'Amps',
        voltage: 480,
        phase: 3,
        lengthInMeters: 0,
        material: 'Copper (Cu)',
        wireSize: '1/0',
        insulationType: 'THHN',
        conduitType: 'EMT',
      );

      expect(result['voltage_drop'], 0.0);
      expect(result['voltage_drop_percent'], 0.0);
    });
  });

  group('NECCalculator - NEC Table Lookups', () {
    test('FLC lookup returns correct values', () {
      // Verify a few known values from Table 430.250
      final flc10hp460v = NECCalculator.getFullLoadCurrent(
        hp: 10,
        voltage: 460,
        phase: 3,
      );
      expect(flc10hp460v, 14.0);

      final flc25hp460v = NECCalculator.getFullLoadCurrent(
        hp: 25,
        voltage: 460,
        phase: 3,
      );
      expect(flc25hp460v, 34.0);
    });

    test('Wire ampacity lookup returns valid values', () {
      final ampacity = NECCalculator.getWireAmpacity(
        wireSize: '10',
        material: 'Copper (Cu)',
        temperatureRating: '75°C',
      );
      expect(ampacity, greaterThan(0));
    });

    test('EGC sizing follows Table 250.122', () {
      final egc = NECCalculator.getGroundWireSize(
        ocpdRating: 100,
        material: 'Copper (Cu)',
      );
      expect(egc, isNotNull);
      expect(
        egc,
        isIn(['8', '6', '4', '3', '2', '1', '1/0', '2/0', '3/0', '4/0']),
      );
    });
  });
}
