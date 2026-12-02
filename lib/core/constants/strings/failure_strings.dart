import '../../error/failure.dart';
import '../../l10n/l10n.dart';

/// User-facing copy of failures.
abstract final class FailureStrings {
  static String of(Failure? failure) => switch (failure) {
    null => '',
    ValidationFailure(:final message) => message,
    StorageFailure() => L10n.current.failureStorage,
    NetworkFailure() => L10n.current.failureNetwork,
    UnexpectedFailure() ||
    UnauthorizedFailure() ||
    ServerFailure() => L10n.current.failureUnexpected,
  };
}
