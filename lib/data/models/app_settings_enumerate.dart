/// Here are all enumerations for application settings
/// Services order options
/// Supported application languages
/// Time formats
/// Date format
library;

enum ServicesOrderOption {
  mostSelling('most_selling'),
  custom('custom');

  const ServicesOrderOption(this.value);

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

enum DateFormats {
  yyyyMMdd('yyyy-MM-dd'),
  MMddyyyy('MM/dd/yyyy'),
  MMMdyyyy('MMM d, yyyy'),
  ddMMyyyy('dd-MM-yyyy');

  const DateFormats(this.value);

  final String value;
}
