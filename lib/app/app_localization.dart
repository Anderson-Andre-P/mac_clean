import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n.dart';
import '../core/l10n/language/language_bloc.dart';

/// Resolves the language and, when it changes, redraws everything below
/// without losing what each screen was doing.
class AppLocalization extends StatefulWidget {
  const AppLocalization({super.key, required this.builder});

  final Widget Function(BuildContext context, Locale locale) builder;

  @override
  State<AppLocalization> createState() => _AppLocalizationState();
}

class _AppLocalizationState extends State<AppLocalization>
    with WidgetsBindingObserver {
  Locale? _shown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => setState(() {});

  static void _redraw(Element element) {
    element
      ..markNeedsBuild()
      ..visitChildren(_redraw);
  }

  @override
  Widget build(BuildContext context) {
    final locale = switch (context.watch<LanguageBloc>().state) {
      AppLanguage.portuguese => L10n.supported.first,
      AppLanguage.english => L10n.supported.last,
      AppLanguage.system => L10n.resolve(
        WidgetsBinding.instance.platformDispatcher.locale,
      ),
    };
    if (locale != _shown) {
      final changed = _shown != null;
      _shown = locale;
      L10n.use(locale);
      // Texts are not inherited, and const widgets would keep the old ones.
      if (changed) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) this.context.visitChildElements(_redraw);
        });
      }
    }
    return widget.builder(context, locale);
  }
}
