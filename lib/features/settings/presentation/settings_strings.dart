/// User-facing copy of the settings feature (pt-BR).
abstract final class SettingsStrings {
  static const title = 'Configurações';
  static const appearance = 'Aparência';
  static const themeSystem = 'Sistema';
  static const themeLight = 'Claro';
  static const themeDark = 'Escuro';
  static const about = 'Sobre';

  static String version(String version, String build) =>
      'Versão $version ($build)';
}
