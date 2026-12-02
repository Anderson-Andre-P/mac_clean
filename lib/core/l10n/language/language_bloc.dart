import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/keys/storage_keys.dart';
import '../../storage/prefs/preferences_storage.dart';

/// What the user asked for; [system] follows macOS.
enum AppLanguage { system, portuguese, english }

sealed class LanguageEvent extends Equatable {
  const LanguageEvent();

  @override
  List<Object?> get props => const [];
}

final class LanguageChanged extends LanguageEvent {
  const LanguageChanged(this.language);

  final AppLanguage language;

  @override
  List<Object?> get props => [language];
}

/// The language chosen, kept between runs.
class LanguageBloc extends Bloc<LanguageEvent, AppLanguage> {
  LanguageBloc(this._prefs)
    : super(
        AppLanguage.values.asNameMap()[_prefs.getString(
              StorageKeys.language,
            )] ??
            AppLanguage.system,
      ) {
    on<LanguageChanged>((event, emit) async {
      emit(event.language);
      await _prefs.setString(StorageKeys.language, event.language.name);
    });
  }

  final PreferencesStorage _prefs;
}
