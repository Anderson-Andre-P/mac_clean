/// How safe it is to remove something.
enum RiskLevel {
  /// Recreated by the system or the app: pre-selected.
  green,

  /// Depends on the user: never pre-selected.
  amber,

  /// Personal data: cannot be selected.
  red,
}
