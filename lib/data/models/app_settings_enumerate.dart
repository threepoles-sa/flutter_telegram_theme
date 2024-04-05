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

enum ElementStatus {
  active,
  inactive,
  completed,
  canceled,
  deleted;

  bool get isCompleted => this == ElementStatus.completed;

  bool get isCanceled => this == ElementStatus.canceled;

  bool get isActive => this == ElementStatus.active;

  bool get isInactive => this == ElementStatus.inactive;

  bool get isDeleted => this == ElementStatus.deleted;

  factory ElementStatus.fromString(String status) {
    switch (status) {
      case 'active':
        return ElementStatus.active;
      case 'inactive':
        return ElementStatus.inactive;
      case 'pending':
        return ElementStatus.active;
      case 'completed':
        return ElementStatus.completed;
      case 'canceled':
        return ElementStatus.canceled;
      case 'deleted':
        return ElementStatus.deleted;
      default:
        return ElementStatus.active;
    }
  }
}

enum FunctionAction {
  addReservation,
  addPurchase,
  other,

  /// Used for action can done locally without any server request
  localAction;

  bool get isAddReservation => this == FunctionAction.addReservation;

  bool get isAddPurchase => this == FunctionAction.addPurchase;

  bool get isOther => this == FunctionAction.other;

  bool get isLocalAction => this == FunctionAction.localAction;
}
