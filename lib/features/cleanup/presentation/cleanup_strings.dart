import '../application/cleanup_state.dart';
import '../domain/entities/clean_category.dart';
import '../domain/entities/clean_report.dart';
import '../domain/entities/disk_part.dart';
import '../../../core/utils/risk_level.dart';

/// User-facing copy of the cleanup feature (pt-BR).
abstract final class CleanupStrings {
  /// Key of the rule reasons shown.
  static const language = 'pt';

  // Home
  static String homeTitle(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => 'Início',
    CleanupScope.dev => 'Caches de desenvolvimento',
  };
  static const diskTitle = 'Disco do Mac';
  static String diskUsage(String used, String total) =>
      '$used usados de $total';
  static const diskFreeLabel = 'Livre';
  static const diskRest = 'macOS e outros';
  static const diskMeasuringRest = 'Ainda medindo';
  static const measuring = 'Medindo…';
  static const notMeasured = 'Não medido';
  static String diskPart(DiskPart part) => switch (part) {
    DiskPart.apps => 'Apps',
    DiskPart.documents => 'Documentos',
    DiskPart.media => 'Fotos, vídeos e músicas',
    DiskPart.appData => 'Dados de apps',
    DiskPart.development => 'Desenvolvimento',
  };
  static const readyTitle = 'Pronto para procurar espaço';
  static String readyMessage(CleanupScope scope) => switch (scope) {
    CleanupScope.mac =>
      'Vamos analisar caches e registros da sua pasta Biblioteca. Nada é '
          'removido nesta etapa.',
    CleanupScope.dev =>
      'Vamos analisar caches do Gradle, npm, CocoaPods, Android e Xcode. Nada '
          'é removido nesta etapa.',
  };
  static const scan = 'Escanear agora';

  // Scanning
  static const scanningTitle = 'Varredura em andamento';
  static const scanningMessage =
      'Procurando espaço recuperável. Nada é removido nesta etapa.';
  static const cleaningMessage =
      'Cada item é conferido de novo antes de ser movido.';
  static String foundSoFar(String size) => '$size encontrados até agora';
  static const cancel = 'Cancelar';

  // Review
  static const reviewTitle = 'Revisão';
  static const reviewHint =
      'Só itens seguros vêm marcados. Tudo vai para a Lixeira e pode ser '
      'restaurado enquanto ela não for esvaziada.';
  static String unreadable(int n) => n == 1
      ? '1 local não pôde ser lido por falta de permissão.'
      : '$n locais não puderam ser lidos por falta de permissão.';
  static const emptyTitle = 'Seu Mac está em ordem';
  static const emptyMessage = 'Não encontramos itens seguros para remover.';
  static const scanAgain = 'Escanear de novo';
  static const clean = 'Limpar';
  static const cleanSelected = 'Limpar selecionados';
  static String cleanAllCaches(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => 'Limpar todos os caches',
    CleanupScope.dev => 'Limpar todos os caches Dev',
  };
  static const expand = 'Mostrar itens';
  static const collapse = 'Ocultar itens';
  static String items(int n) => n == 1 ? '1 item' : '$n itens';
  static String selection(int n, String size) => '${items(n)} · $size';
  static String category(CleanCategory category) => switch (category) {
    CleanCategory.appCaches => 'Caches de apps',
    CleanCategory.browserCaches => 'Cache de navegadores',
    CleanCategory.logs => 'Logs',
    CleanCategory.devCaches => 'Caches de desenvolvimento',
  };
  static String risk(RiskLevel risk) => switch (risk) {
    RiskLevel.green => 'Seguro',
    RiskLevel.amber => 'Revise',
    RiskLevel.red => 'Bloqueado',
  };

  // Confirmation
  static String confirmTitle(String size) => 'Mover $size para a Lixeira?';
  static String confirmAllTitle(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => 'Limpar todos os caches do Mac?',
    CleanupScope.dev => 'Limpar todos os caches Dev?',
  };
  static String confirmMessage(int n, String size) =>
      '${items(n)}, $size no total. Você pode restaurar tudo pela Lixeira '
      'enquanto ela não for esvaziada.';
  static String confirmAllNote(CleanupScope scope) => switch (scope) {
    CleanupScope.mac => 'Caches de desenvolvimento não entram.',
    CleanupScope.dev => 'Builds, projetos e emuladores não entram.',
  };
  static const confirm = 'Mover para a Lixeira';

  // Result
  static const cleaning = 'Movendo para a Lixeira…';
  static const resultTitle = 'Limpeza concluída';
  static String moved(String size) => '$size movidos para a Lixeira';
  static const movedNothing = 'Nada foi movido';
  static const trashNote =
      'O espaço só é liberado no disco quando você esvazia a Lixeira.';
  static const openTrash = 'Abrir a Lixeira';
  static const backToReview = 'Voltar à revisão';
  static const backHome = 'Voltar ao início';
  static const skippedTitle = 'Não foi possível mover';
  static String skipReason(SkipReason reason) => switch (reason) {
    SkipReason.blocked => 'Bloqueado pela proteção',
    SkipReason.appOpen =>
      'O app ou processo está aberto. Feche e tente de novo',
    SkipReason.failed => 'O macOS não permitiu mover',
  };

  // Failure
  static const failureTitle = 'Não deu certo';
  static const retry = 'Tentar de novo';
}
