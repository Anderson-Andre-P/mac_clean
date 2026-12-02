import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'limits_store.dart';

sealed class LimitsEvent extends Equatable {
  const LimitsEvent(this.value);

  final int value;

  @override
  List<Object?> get props => [value];
}

final class IdleDaysChanged extends LimitsEvent {
  const IdleDaysChanged(super.value);
}

final class LargeFileChanged extends LimitsEvent {
  const LargeFileChanged(super.value);
}

final class OldDownloadChanged extends LimitsEvent {
  const OldDownloadChanged(super.value);
}

final class LimitsState extends Equatable {
  const LimitsState({
    required this.idleDays,
    required this.largeMegabytes,
    required this.oldDownloadDays,
  });

  final int idleDays;
  final int largeMegabytes;
  final int oldDownloadDays;

  @override
  List<Object?> get props => [idleDays, largeMegabytes, oldDownloadDays];
}

/// Limits the user can change (RF33).
class LimitsBloc extends Bloc<LimitsEvent, LimitsState> {
  LimitsBloc(this._store) : super(_stateOf(_store)) {
    on<IdleDaysChanged>((event, emit) async {
      await _store.setIdleDays(event.value);
      emit(_stateOf(_store));
    });
    on<OldDownloadChanged>((event, emit) async {
      await _store.setOldDownloadDays(event.value);
      emit(_stateOf(_store));
    });
    on<LargeFileChanged>((event, emit) async {
      await _store.setLargeMegabytes(event.value);
      emit(_stateOf(_store));
    });
  }

  final LimitsStore _store;

  static LimitsState _stateOf(LimitsStore store) => LimitsState(
    idleDays: store.idleDays,
    largeMegabytes: store.largeMegabytes,
    oldDownloadDays: store.oldDownloadDays,
  );
}
