import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_exception.dart';
import '../system/system_gateway.dart';

/// Shows [path] selected in Finder.
final class FinderRevealed extends Equatable {
  const FinderRevealed(this.path);

  final String path;

  @override
  List<Object?> get props => [path];
}

/// Opens Finder; the state only counts how many times it could not.
class FinderBloc extends Bloc<FinderRevealed, int> {
  FinderBloc(this._system) : super(0) {
    on<FinderRevealed>((event, emit) async {
      try {
        await _system.revealInFinder(event.path);
      } on AppException {
        emit(state + 1);
      }
    });
  }

  final SystemGateway _system;
}
