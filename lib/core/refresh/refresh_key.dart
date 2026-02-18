import 'package:salon_template/routes/deep_links.dart';

/// Typed keys for screen refresh identification.
///
/// Each value references a [DeepLinks] constant for compiler safety.
/// If a [DeepLinks] constant is renamed, the corresponding [RefreshKey]
/// will fail to compile — surfacing the issue immediately.
enum RefreshKey {
  home(DeepLinks.navigationBar),
  reservationManagement(DeepLinks.reservationManagement),
  purchasesManagement(DeepLinks.purchasesManagement);

  const RefreshKey(this.value);
  final String value;
}
