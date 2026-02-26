/// Keys used to identify which screen needs a refresh.
///
/// These correspond to the [DeepLinks] constants for consistency,
/// but are strongly typed here to avoid string typos when marking
/// screens as stale.
enum StaleKey {
  home,
  reservationManagement,
  purchasesManagement,
  specialists,
  contracts,
  incentives,
  services,
  packages,
  settings,
}
