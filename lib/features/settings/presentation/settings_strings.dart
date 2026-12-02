/// User-facing copy of the settings feature (pt-BR).
abstract final class SettingsStrings {
  static const title = 'Configurações';
  static const appearance = 'Aparência';
  static const themeSystem = 'Sistema';
  static const themeLight = 'Claro';
  static const themeDark = 'Escuro';
  static const devMode = 'Modo Dev';
  static const devModeHint =
      'Mostra a aba Dev, para limpar caches de ferramentas de programação.';
  static const limits = 'Limites';
  static const largeLabel = 'Arquivo grande a partir de';
  static const downloadLabel = 'Download antigo depois de';
  static const idleLabel = 'Projeto parado depois de';
  static String megabytes(int n) => n >= 1000 ? '${n ~/ 1000} GB' : '$n MB';
  static String days(int n) => '$n dias';
  static const protectedFolders = 'Pastas protegidas';
  static const protectedHint =
      'O app nunca remove nada destas pastas. Use também para ignorar projetos.';
  static const about = 'Sobre';

  static String version(String version, String build) =>
      'Versão $version ($build)';
}
