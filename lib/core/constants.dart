class AppConstants {
  static const String appName = 'VOLT.AI';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'NEC Electrical Code Calculator';

  // NEC Editions
  static const List<String> necEditions = ['NEC 2023', 'NEC 2020'];

  // Conductor Materials
  static const List<String> conductorMaterials = [
    'Copper (Cu)',
    'Aluminum (Al)',
  ];

  // Voltage Options
  static const List<int> voltageOptions = [
    120,
    208,
    230,
    240,
    277,
    380,
    400,
    460,
    480,
    575,
    600,
  ];

  // Phase Options
  static const List<String> phaseOptions = ['1 Phase', '3 Phases'];

  // Insulation Types
  static const List<String> insulationTypes = [
    'THHN',
    'THWN-2',
    'XHHW',
    'USE-2',
  ];

  // Conduit Types
  static const List<String> conduitTypes = ['EMT', 'IMC', 'RMC', 'PVC', 'LFMC'];

  // Standard AWG / kcmil sizes used across calculators
  static const List<String> awgSizes = [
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
    '600',
    '750',
    '1000',
  ];

  // Temperature Ratings
  static const List<String> temperatureRatings = ['60°C', '75°C', '90°C'];

  // Legal Disclaimer
  static const String legalDisclaimer = '''
IMPORTANT LEGAL NOTICE

This application is an assistance tool for electrical calculations based on the National Electrical Code (NEC).

• The results provided are GUIDELINE only and must be verified by a certified professional.

• The user is responsible for validating all calculations before implementation.

• This application does NOT replace the professional judgment of an electrical engineer or certified electrician.

• Always consult the current NEC edition and applicable local regulations.

By continuing, you acknowledge that you have read and understood this notice.
''';
}
