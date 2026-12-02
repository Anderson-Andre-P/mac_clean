import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../constants/keys/storage_keys.dart';
import '../storage/prefs/preferences_storage.dart';

sealed class DevModeEvent extends Equatable {
  const DevModeEvent();

  @override
  List<Object?> get props => const [];
}

/// Restores the choice of a previous run.
final class DevModeStarted extends DevModeEvent {
  const DevModeStarted();
}

final class DevModeChanged extends DevModeEvent {
  const DevModeChanged({required this.enabled});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

final class DevModeState extends Equatable {
  const DevModeState({this.enabled = false});

  final bool enabled;

  @override
  List<Object?> get props => [enabled];
}

/// Dev Mode (RF-DEV01): off until the user turns it on.
class DevModeBloc extends Bloc<DevModeEvent, DevModeState> {
  DevModeBloc(this._prefs) : super(const DevModeState()) {
    on<DevModeStarted>(
      (event, emit) => emit(
        DevModeState(enabled: _prefs.getString(StorageKeys.devMode) == _on),
      ),
    );
    on<DevModeChanged>((event, emit) async {
      emit(DevModeState(enabled: event.enabled));
      await _prefs.setString(StorageKeys.devMode, event.enabled ? _on : _off);
    });
  }

  static const _on = 'on';
  static const _off = 'off';

  final PreferencesStorage _prefs;
}
