import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/result.dart';
import '../domain/entities/disk_part.dart';
import '../domain/usecases/measure_disk_part.dart';

sealed class DiskUsageEvent extends Equatable {
  const DiskUsageEvent();

  @override
  List<Object?> get props => const [];
}

/// Measures every part again, keeping the previous numbers meanwhile.
final class DiskUsageRequested extends DiskUsageEvent {
  const DiskUsageRequested();
}

final class DiskUsageState extends Equatable {
  const DiskUsageState({this.parts = const {}, this.measuring = false});

  /// Missing while not measured, or when it could not be.
  final Map<DiskPart, int> parts;
  final bool measuring;

  int get knownBytes => parts.values.fold(0, (sum, bytes) => sum + bytes);

  @override
  List<Object?> get props => [parts, measuring];
}

/// How much each part of the disk takes, one at a time.
class DiskUsageBloc extends Bloc<DiskUsageEvent, DiskUsageState> {
  DiskUsageBloc(this._measure) : super(const DiskUsageState()) {
    on<DiskUsageRequested>(_onRequested);
  }

  final MeasureDiskPart _measure;

  Future<void> _onRequested(
    DiskUsageRequested event,
    Emitter<DiskUsageState> emit,
  ) async {
    if (state.measuring) return;
    emit(DiskUsageState(parts: state.parts, measuring: true));
    for (final part in DiskPart.values) {
      final result = await _measure(part);
      if (isClosed) return;
      if (result case Success(:final value)) {
        emit(
          DiskUsageState(parts: {...state.parts, part: value}, measuring: true),
        );
      }
    }
    emit(DiskUsageState(parts: state.parts));
  }
}
