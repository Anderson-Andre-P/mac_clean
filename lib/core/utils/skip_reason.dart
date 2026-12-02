/// Why something stayed on disk.
enum SkipReason {
  /// Refused by the safety rules.
  blocked,

  /// The app that owns it is open.
  appOpen,

  /// The system could not move it.
  failed,
}
