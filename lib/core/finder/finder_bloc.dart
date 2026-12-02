import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_exception.dart';
import '../system/system_gateway.dart';

sealed class FinderEvent extends Equatable {
  const FinderEvent(this.path);

  final String path;

  @override
  List<Object?> get props => [path];
}

/// Shows [path] selected in Finder.
final class FinderRevealed extends FinderEvent {
  const FinderRevealed(super.path);
}

/// Opens Quick Look on [path] (RF17).
final class FinderPreviewed extends FinderEvent {
  const FinderPreviewed(super.path);
}

/// Looks at files; the state only counts how many times it could not.
class FinderBloc extends Bloc<FinderEvent, int> {
  FinderBloc(this._system) : super(0) {
    on<FinderRevealed>(
      (event, emit) => _try(() => _system.revealInFinder(event.path), emit),
    );
    on<FinderPreviewed>(
      (event, emit) => _try(() => _system.quickLook(event.path), emit),
    );
  }

  final SystemGateway _system;

  Future<void> _try(Future<void> Function() action, Emitter<int> emit) async {
    try {
      await action();
    } on AppException {
      emit(state + 1);
    }
  }
}
