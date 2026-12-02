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
  static const protectedFolders = 'Pastas protegidas';
  static const protectedHint =
      'O app nunca remove nada destas pastas. Use também para ignorar projetos.';
  static const about = 'Sobre';

  static String version(String version, String build) =>
      'Versão $version ($build)';
}
