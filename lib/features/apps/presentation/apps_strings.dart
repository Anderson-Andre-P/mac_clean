import '../../../core/utils/risk_level.dart';
import '../../../core/utils/skip_reason.dart';
import '../domain/entities/app_file.dart';

/// User-facing copy of the apps feature (pt-BR).
abstract final class AppsStrings {
  static const title = 'Aplicativos';
  static String summary(int n, String size) =>
      '${n == 1 ? '1 app' : '$n apps'} · $size';
  static const search = 'Buscar aplicativo';
  static const noMatch = 'Nenhum aplicativo com esse nome.';
  static const measuring = 'Calculando…';
  static const system = 'Vem com o macOS ou não pode ser removido';
  static const clearCache = 'Limpar cache';
  static const uninstall = 'Desinstalar';
  static const emptyTitle = 'Nenhum app encontrado';
  static const emptyMessage = 'Não há apps na pasta Aplicativos.';
  static const reload = 'Atualizar';
  static const failureTitle = 'Não deu certo';

  static String sizes(String app, String other) =>
      'App $app · Dados e caches $other';
  static String lastUsed(DateTime? date, DateTime now) {
    if (date == null) return 'Último uso desconhecido';
    final days = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(date.year, date.month, date.day)).inDays;
    return switch (days) {
      <= 0 => 'Usado hoje',
      1 => 'Usado ontem',
      < 30 => 'Usado há $days dias',
      < 60 => 'Usado há 1 mês',
      < 365 => 'Usado há ${days ~/ 30} meses',
      < 730 => 'Usado há 1 ano',
      _ => 'Usado há ${days ~/ 365} anos',
    };
  }

  // Uninstall
  static String uninstallTitle(String name) => 'Desinstalar $name';
  static const back = 'Voltar aos apps';
  static const hint =
      'Dados e preferências não vêm marcados. Marque um a um se quiser remover '
      'tudo. Apps que exigem senha devem ser removidos pelo Finder.';
  static String kind(AppFileKind kind) => switch (kind) {
    AppFileKind.app => 'Aplicativo',
    AppFileKind.cache => 'Cache',
    AppFileKind.logs => 'Logs',
    AppFileKind.savedState => 'Estado das janelas',
    AppFileKind.preferences => 'Preferências',
    AppFileKind.data => 'Dados do app',
  };
  static String risk(RiskLevel risk) => switch (risk) {
    RiskLevel.green => 'Seguro',
    RiskLevel.amber => 'Revise',
    RiskLevel.red => 'Bloqueado',
  };
  static String selection(int n, String size) =>
      '${n == 1 ? '1 item' : '$n itens'} · $size';
  static const move = 'Mover para a Lixeira';
  static String confirmTitle(String name) => 'Mover itens de $name?';
  static String confirmMessage(int n, String size) =>
      '${selection(n, size)}. Você pode restaurar pela Lixeira enquanto ela '
      'não for esvaziada.';

  // Outcome
  static String moved(String size) => '$size movidos para a Lixeira';
  static const movedNothing = 'Nada foi movido';
  static String skipped(int n, SkipReason reason) {
    final why = switch (reason) {
      SkipReason.blocked => 'bloqueado pela proteção',
      SkipReason.appOpen => 'o app está aberto, feche e tente de novo',
      SkipReason.failed =>
        'o macOS não permitiu; se pedir senha, remova pelo Finder',
    };
    return '${n == 1 ? '1 item ficou' : '$n itens ficaram'}: $why.';
  }
}
