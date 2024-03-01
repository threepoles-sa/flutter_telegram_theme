/// Here are all enumerations for application settings
/// Services order options
/// Supported application languages
/// Time formats
/// Date format
library;

enum ServicesOrderOption {
  /// Order services by most selling
  mostSelling('most_selling'),

  /// Order services by custom order (user defined)
  custom('custom');

  bool get isMostSelling => this == ServicesOrderOption.mostSelling;
  bool get isCustom => this == ServicesOrderOption.custom;

  const ServicesOrderOption(this.value);

  factory ServicesOrderOption.fromString(String value) {
    switch (value) {
      case 'most_selling':
        return ServicesOrderOption.mostSelling;
      case 'custom':
        return ServicesOrderOption.custom;
      default:
        return ServicesOrderOption.mostSelling;
    }
  }

  final String value;
}

enum Language {
  ar('ar'),
  en('en');

  const Language(this.value);

  final String value;
}

enum TimeFormats {
  h12('h:mm a'),
  h24('HH:mm');

  const TimeFormats(this.value);

  final String value;
}

/// Enumeration of different date formats.
/// Each format is represented as a string.
/// Example usage:
/// ```
/// DateFormat format = DateFormat.yyyyMMdd;
/// String formattedDate = format.format(DateTime.now());
/// ```
enum DateFormats {
  /// Format: yyyy-MM-dd
  yyyyMMdd('yyyy-MM-dd'),

  /// Format: MM/dd/yyyy
  MMddyyyy('MM/dd/yyyy'),

  /// Format: MMM d, yyyy
  MMMdyyyy('MMM d, yyyy'),

  /// Format: dd-MM-yyyy
  ddMMyyyy('dd-MM-yyyy');

  const DateFormats(this.value);

  final String value;
}
