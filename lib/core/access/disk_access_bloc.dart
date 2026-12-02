import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../error/app_exception.dart';
import '../system/system_gateway.dart';

sealed class DiskAccessEvent extends Equatable {
  const DiskAccessEvent();

  @override
  List<Object?> get props => const [];
}

final class DiskAccessChecked extends DiskAccessEvent {
  const DiskAccessChecked();
}

/// Opens Full Disk Access in System Settings.
final class DiskAccessSettingsOpened extends DiskAccessEvent {
  const DiskAccessSettingsOpened();
}

/// Whether the app can read the whole disk. Optional: without it some
/// folders are just left out.
final class DiskAccessState extends Equatable {
  const DiskAccessState({this.granted = false});

  final bool granted;

  @override
  List<Object?> get props => [granted];
}

class DiskAccessBloc extends Bloc<DiskAccessEvent, DiskAccessState> {
  DiskAccessBloc(this._system) : super(const DiskAccessState()) {
    on<DiskAccessChecked>((event, emit) async {
      try {
        emit(DiskAccessState(granted: await _system.hasFullDiskAccess()));
      } on AppException {
        emit(const DiskAccessState());
      }
    });
    on<DiskAccessSettingsOpened>((event, emit) async {
      try {
        await _system.openPrivacySettings();
      } on AppException {
        // Nothing to undo: the user can open System Settings by hand.
      }
    });
  }

  final SystemGateway _system;
}
