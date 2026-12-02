// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get welcomeTitle => 'Boas-vindas ao Mac Clean';

  @override
  String get welcomeSubtitle =>
      'Libere espaço com poucos cliques e sem surpresas.';

  @override
  String get welcomePointTrash =>
      'Tudo vai para a Lixeira: você pode restaurar enquanto não a esvaziar.';

  @override
  String get welcomePointSafe =>
      'Código-fonte, .git e chaves nunca são removidos.';

  @override
  String get welcomePointPrivate =>
      'Nada sai do seu Mac: sem conta, sem internet e sem telemetria.';

  @override
  String get welcomeStart => 'Começar';

  @override
  String get cleanupHomeTitleMac => 'Início';

  @override
  String get cleanupHomeTitleDev => 'Caches de desenvolvimento';

  @override
  String get cleanupDiskTitle => 'Disco do Mac';

  @override
  String cleanupDiskUsage(Object used, Object total) {
    return '$used usados de $total';
  }

  @override
  String get cleanupDiskFreeLabel => 'Livre';

  @override
  String get cleanupDiskRest => 'macOS e outros';

  @override
  String get cleanupDiskMeasuringRest => 'Ainda medindo';

  @override
  String get cleanupMeasuring => 'Medindo…';

  @override
  String get cleanupNotMeasured => 'Não medido';

  @override
  String get cleanupDiskPartApps => 'Apps';

  @override
  String get cleanupDiskPartDocuments => 'Documentos';

  @override
  String get cleanupDiskPartMedia => 'Fotos, vídeos e músicas';

  @override
  String get cleanupDiskPartAppData => 'Dados de apps';

  @override
  String get cleanupDiskPartDevelopment => 'Desenvolvimento';

  @override
  String get cleanupReadyTitle => 'Pronto para procurar espaço';

  @override
  String get cleanupReadyMessageMac =>
      'Vamos analisar caches e registros da sua pasta Biblioteca. Nada é removido nesta etapa.';

  @override
  String get cleanupReadyMessageDev =>
      'Vamos analisar caches do Gradle, npm, CocoaPods, Android e Xcode. Nada é removido nesta etapa.';

  @override
  String get cleanupScan => 'Escanear agora';

  @override
  String get cleanupScanningTitle => 'Varredura em andamento';

  @override
  String get cleanupScanningMessage =>
      'Procurando espaço recuperável. Nada é removido nesta etapa.';

  @override
  String get cleanupCleaningMessage =>
      'Cada item é conferido de novo antes de ser movido.';

  @override
  String cleanupFoundSoFar(Object size) {
    return '$size encontrados até agora';
  }

  @override
  String get cleanupCancel => 'Cancelar';

  @override
  String get cleanupReviewTitle => 'Revisão';

  @override
  String get cleanupReviewHint =>
      'Só itens seguros vêm marcados. Tudo vai para a Lixeira e pode ser restaurado enquanto ela não for esvaziada.';

  @override
  String get cleanupUnreadableOne =>
      '1 local não pôde ser lido por falta de permissão.';

  @override
  String cleanupUnreadableOther(Object n) {
    return '$n locais não puderam ser lidos por falta de permissão.';
  }

  @override
  String get cleanupEmptyTitle => 'Seu Mac está em ordem';

  @override
  String get cleanupEmptyMessage =>
      'Não encontramos itens seguros para remover.';

  @override
  String get cleanupScanAgain => 'Escanear de novo';

  @override
  String get cleanupClean => 'Limpar';

  @override
  String get cleanupCleanSelected => 'Limpar selecionados';

  @override
  String get cleanupCleanAllCachesMac => 'Limpar todos os caches';

  @override
  String get cleanupCleanAllCachesDev => 'Limpar todos os caches Dev';

  @override
  String get cleanupExpand => 'Mostrar itens';

  @override
  String get cleanupCollapse => 'Ocultar itens';

  @override
  String get cleanupItemsOne => '1 item';

  @override
  String cleanupItemsOther(Object n) {
    return '$n itens';
  }

  @override
  String cleanupSelectionOne(Object size) {
    return '1 item · $size';
  }

  @override
  String cleanupSelectionOther(Object n, Object size) {
    return '$n itens · $size';
  }

  @override
  String get cleanupCategoryAppCaches => 'Caches de apps';

  @override
  String get cleanupCategoryBrowserCaches => 'Cache de navegadores';

  @override
  String get cleanupCategoryLogs => 'Logs';

  @override
  String get cleanupCategoryDevCaches => 'Caches de desenvolvimento';

  @override
  String get cleanupRiskGreen => 'Seguro';

  @override
  String get cleanupRiskAmber => 'Revise';

  @override
  String get cleanupRiskRed => 'Bloqueado';

  @override
  String cleanupConfirmTitle(Object size) {
    return 'Mover $size para a Lixeira?';
  }

  @override
  String get cleanupConfirmAllTitleMac => 'Limpar todos os caches do Mac?';

  @override
  String get cleanupConfirmAllTitleDev => 'Limpar todos os caches Dev?';

  @override
  String cleanupConfirmMessage(Object items, Object size) {
    return '$items, $size no total. Você pode restaurar tudo pela Lixeira enquanto ela não for esvaziada.';
  }

  @override
  String get cleanupConfirmAllNoteMac =>
      'Caches de desenvolvimento não entram.';

  @override
  String get cleanupConfirmAllNoteDev =>
      'Builds, projetos e emuladores não entram.';

  @override
  String get cleanupConfirm => 'Mover para a Lixeira';

  @override
  String get cleanupCleaning => 'Movendo para a Lixeira…';

  @override
  String get cleanupResultTitle => 'Limpeza concluída';

  @override
  String cleanupMoved(Object size) {
    return '$size movidos para a Lixeira';
  }

  @override
  String get cleanupMovedNothing => 'Nada foi movido';

  @override
  String get cleanupTrashNote =>
      'O espaço só é liberado no disco quando você esvazia a Lixeira.';

  @override
  String get cleanupOpenTrash => 'Abrir a Lixeira';

  @override
  String get cleanupBackToReview => 'Voltar à revisão';

  @override
  String get cleanupBackHome => 'Voltar ao início';

  @override
  String get cleanupSkippedTitle => 'Não foi possível mover';

  @override
  String get cleanupSkipReasonBlocked => 'Bloqueado pela proteção';

  @override
  String get cleanupSkipReasonAppOpen =>
      'O app ou processo está aberto. Feche e tente de novo';

  @override
  String get cleanupSkipReasonFailed => 'O macOS não permitiu mover';

  @override
  String get cleanupFailureTitle => 'Não deu certo';

  @override
  String get cleanupRetry => 'Tentar de novo';

  @override
  String get homeAppName => 'Mac Clean';

  @override
  String get homeCleanup => 'Limpeza';

  @override
  String get homeApps => 'Aplicativos';

  @override
  String get homeFiles => 'Arquivos';

  @override
  String get homeSpaceMap => 'Mapa';

  @override
  String get homeDev => 'Dev';

  @override
  String get homeTabLarge => 'Grandes';

  @override
  String get homeTabDuplicates => 'Duplicados';

  @override
  String get homeTabInstallers => 'Instaladores';

  @override
  String get homeTabDownloads => 'Downloads';

  @override
  String get homeTabCaches => 'Caches';

  @override
  String get homeTabProjects => 'Projetos';

  @override
  String get homeTabPackages => 'APKs';

  @override
  String get homeTabEmulators => 'Emuladores';

  @override
  String get homeTabSimulators => 'Simuladores';

  @override
  String get homeSettings => 'Configurações';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsAppearance => 'Aparência';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsDevMode => 'Modo Dev';

  @override
  String get settingsDevModeHint =>
      'Mostra a aba Dev, para limpar caches de ferramentas de programação.';

  @override
  String get settingsLimits => 'Limites';

  @override
  String get settingsLargeLabel => 'Arquivo grande a partir de';

  @override
  String get settingsDownloadLabel => 'Download antigo depois de';

  @override
  String get settingsIdleLabel => 'Projeto parado depois de';

  @override
  String settingsMegabytes(Object n) {
    return '$n MB';
  }

  @override
  String settingsGigabytes(Object n) {
    return '$n GB';
  }

  @override
  String settingsDays(Object n) {
    return '$n dias';
  }

  @override
  String get settingsProtectedFolders => 'Pastas protegidas';

  @override
  String get settingsProtectedHint =>
      'O app nunca remove nada destas pastas. Use também para ignorar projetos.';

  @override
  String get settingsAbout => 'Sobre';

  @override
  String settingsVersion(Object version, Object build) {
    return 'Versão $version ($build)';
  }

  @override
  String get spaceMapTitle => 'Mapa de espaço';

  @override
  String get spaceMapHint =>
      'Veja o que ocupa sua pasta. Esta tela só mostra; nada é removido aqui.';

  @override
  String get spaceMapSearch => 'Buscar por nome ou extensão nesta pasta';

  @override
  String get spaceMapNoMatch => 'Nada com esse nome nesta pasta.';

  @override
  String get spaceMapStart => 'Analisar';

  @override
  String get spaceMapBack => 'Voltar';

  @override
  String get spaceMapMeasuringTitle => 'Mapeamento em andamento';

  @override
  String get spaceMapMeasuringMessage =>
      'Medindo o tamanho de cada pasta. Nada é removido.';

  @override
  String spaceMapProgress(Object done, Object total) {
    return '$done de $total itens medidos';
  }

  @override
  String get spaceMapStop => 'Parar e ver o que já foi medido';

  @override
  String get spaceMapNotMeasured => 'Não medido';

  @override
  String get spaceMapPartial => 'Parcial';

  @override
  String get spaceMapHome => 'Sua pasta';

  @override
  String get spaceMapEmptyTitle => 'Pasta vazia';

  @override
  String get spaceMapEmptyMessage => 'Não há nada aqui.';

  @override
  String get spaceMapFailureTitle => 'Não foi possível abrir';

  @override
  String get spaceMapOpen => 'Abrir';

  @override
  String get inventoryTitleProjects => 'Projetos e builds';

  @override
  String get inventoryTitlePackages => 'APKs e AABs';

  @override
  String get inventoryTitleEmulators => 'Emuladores Android';

  @override
  String get inventoryTitleSimulators => 'Simuladores iOS';

  @override
  String get inventoryTitleLargeFiles => 'Arquivos grandes';

  @override
  String get inventoryTitleDuplicates => 'Duplicados';

  @override
  String get inventoryTitleInstallers => 'Instaladores';

  @override
  String get inventoryTitleOldDownloads => 'Downloads antigos';

  @override
  String get inventoryHintProjects =>
      'Pastas geradas (build, node_modules, Pods) dos seus projetos. Código-fonte, .git e chaves nunca entram.';

  @override
  String get inventoryHintPackages =>
      'Pacotes em Downloads, Mesa, Documentos e nas pastas de projetos. Confira se não é um release que você ainda usa.';

  @override
  String get inventoryHintEmulators =>
      'Apague o emulador inteiro, resete para o estado de fábrica ou limpe só o cache. Feche o emulador antes; o Android Studio não é necessário.';

  @override
  String get inventoryHintSimulators =>
      'Simuladores do Xcode, apagados pela ferramenta da Apple. Não vão para a Lixeira: a exclusão é definitiva. Feche o simulador antes.';

  @override
  String get inventoryHintLargeFiles =>
      'Arquivos pessoais a partir do tamanho escolhido em Configurações. A Biblioteca e repositórios ficam de fora.';

  @override
  String get inventoryHintDuplicates =>
      'Arquivos idênticos com 10 MB ou mais. A última cópia nunca é removida.';

  @override
  String get inventoryHintInstallers =>
      'Arquivos .dmg, .pkg, .iso, .xip e .zip em Downloads, Mesa e Documentos. Um .zip pode guardar algo seu: confira antes.';

  @override
  String get inventoryHintOldDownloads =>
      'Arquivos em Downloads sem alteração há mais tempo que o prazo escolhido em Configurações.';

  @override
  String get inventoryOneByOne => 'Cada item é removido individualmente.';

  @override
  String get inventorySearch => 'Procurar';

  @override
  String get inventorySearchAgain => 'Procurar de novo';

  @override
  String get inventorySearchingTitle => 'Varredura em andamento';

  @override
  String inventorySearching(Object title) {
    return 'Procurando em $title. Isso pode levar alguns minutos e nada é removido nesta etapa.';
  }

  @override
  String get inventoryRemoving => 'Removendo…';

  @override
  String get inventoryDeletingMessage =>
      'O simulador é conferido antes de ser apagado.';

  @override
  String get inventoryMoving => 'Movendo para a Lixeira…';

  @override
  String get inventoryMovingMessage =>
      'O item é conferido de novo antes de ir.';

  @override
  String get inventoryCancel => 'Cancelar';

  @override
  String get inventoryEmptyTitle => 'Nada encontrado';

  @override
  String get inventoryEmptyMessage => 'Não há nada para remover aqui.';

  @override
  String get inventoryNoFolders =>
      'Escolha ao menos uma pasta para procurar projetos.';

  @override
  String get inventoryProjectFolders => 'Pastas de projetos';

  @override
  String get inventoryFailureTitle => 'Não deu certo';

  @override
  String get inventoryMove => 'Mover para a Lixeira';

  @override
  String inventorySummaryOne(Object size) {
    return '1 item · $size';
  }

  @override
  String inventorySummaryOther(Object n, Object size) {
    return '$n itens · $size';
  }

  @override
  String get inventoryTypeBuild => 'Build';

  @override
  String get inventoryTypeDependencies => 'Dependências';

  @override
  String get inventoryTypePackage => 'Pacote Android';

  @override
  String get inventoryTypeEmulator => 'Emulador com dados';

  @override
  String get inventoryTypeEmulatorCache => 'Só o cache';

  @override
  String get inventoryTypeEmulatorData =>
      'Só os dados: volta ao estado de fábrica';

  @override
  String get inventoryTypeSimulator => 'Simulador com apps e dados';

  @override
  String get inventoryTypeFile => 'Arquivo';

  @override
  String get inventoryTypeDuplicate => 'Cópia';

  @override
  String get inventoryTypeInstaller => 'Instalador';

  @override
  String get inventoryTypeDownload => 'Download';

  @override
  String get inventoryRiskGreen => 'Seguro';

  @override
  String get inventoryRiskAmber => 'Revise';

  @override
  String get inventoryRiskRed => 'Bloqueado';

  @override
  String inventoryModifiedOn(Object day, Object month, Object year) {
    return 'alterado em $day/$month/$year';
  }

  @override
  String get inventoryReset => 'Resetar emulador';

  @override
  String get inventoryDeleteForever => 'Apagar definitivamente';

  @override
  String inventoryConfirmTitleEmulatorData(Object name) {
    return 'Resetar \"$name\"?';
  }

  @override
  String inventoryConfirmTitleSimulator(Object name) {
    return 'Apagar \"$name\" para sempre?';
  }

  @override
  String inventoryConfirmTitle(Object name) {
    return 'Mover \"$name\"?';
  }

  @override
  String inventoryConfirmSimulator(Object size) {
    return '$size. O simulador e os apps e dados dentro dele serão apagados para sempre. Não vão para a Lixeira e não é possível desfazer.';
  }

  @override
  String get inventoryConfirmMessageEmulator =>
      'Os apps e dados dentro do emulador vão junto. ';

  @override
  String get inventoryConfirmMessageEmulatorData =>
      'Apps, contas, dados e snapshots voltam ao estado de fábrica na próxima abertura. O cartão SD e as configurações ficam. ';

  @override
  String get inventoryConfirmMessageDependencies =>
      'Serão baixadas de novo quando precisar. ';

  @override
  String get inventoryConfirmMessageBuild =>
      'Será gerado de novo no próximo build. ';

  @override
  String inventoryConfirmMove(Object size, Object note) {
    return '$size. ${note}Você pode restaurar pela Lixeira enquanto ela não for esvaziada.';
  }

  @override
  String inventoryDoneEmulatorData(Object size) {
    return 'Emulador resetado: $size na Lixeira';
  }

  @override
  String inventoryDoneSimulator(Object size) {
    return 'Simulador apagado: $size';
  }

  @override
  String inventoryDone(Object size) {
    return '$size movidos para a Lixeira';
  }

  @override
  String get inventoryNotMoved => 'Nada foi removido';

  @override
  String get inventoryReasonBlocked => 'Bloqueado pela proteção.';

  @override
  String get inventoryReasonAppOpen => 'Está aberto. Feche e tente de novo.';

  @override
  String get inventoryReasonFailed => 'O macOS não permitiu.';

  @override
  String get appsTitle => 'Aplicativos';

  @override
  String appsSummaryOne(Object size) {
    return '1 app · $size';
  }

  @override
  String appsSummaryOther(Object n, Object size) {
    return '$n apps · $size';
  }

  @override
  String get appsSearch => 'Buscar aplicativo';

  @override
  String get appsNoMatch => 'Nenhum aplicativo com esse nome.';

  @override
  String get appsMeasuring => 'Calculando…';

  @override
  String get appsSystem => 'Vem com o macOS ou não pode ser removido';

  @override
  String get appsClearCache => 'Limpar cache';

  @override
  String get appsUninstall => 'Desinstalar';

  @override
  String get appsEmptyTitle => 'Nenhum app encontrado';

  @override
  String get appsEmptyMessage => 'Não há apps na pasta Aplicativos.';

  @override
  String get appsReload => 'Atualizar';

  @override
  String get appsFailureTitle => 'Não deu certo';

  @override
  String appsSizes(Object app, Object other) {
    return 'App $app · Dados e caches $other';
  }

  @override
  String get appsLastUsedUnknown => 'Último uso desconhecido';

  @override
  String get appsUsedToday => 'Usado hoje';

  @override
  String get appsUsedYesterday => 'Usado ontem';

  @override
  String appsUsedDays(Object days) {
    return 'Usado há $days dias';
  }

  @override
  String get appsUsedMonth => 'Usado há 1 mês';

  @override
  String appsUsedMonths(Object n) {
    return 'Usado há $n meses';
  }

  @override
  String get appsUsedYear => 'Usado há 1 ano';

  @override
  String appsUsedYears(Object n) {
    return 'Usado há $n anos';
  }

  @override
  String appsUninstallTitle(Object name) {
    return 'Desinstalar $name';
  }

  @override
  String get appsBack => 'Voltar aos apps';

  @override
  String get appsHint =>
      'Dados e preferências não vêm marcados. Marque um a um se quiser remover tudo. Apps que exigem senha devem ser removidos pelo Finder.';

  @override
  String get appsKindApp => 'Aplicativo';

  @override
  String get appsKindCache => 'Cache';

  @override
  String get appsKindLogs => 'Logs';

  @override
  String get appsKindSavedState => 'Estado das janelas';

  @override
  String get appsKindPreferences => 'Preferências';

  @override
  String get appsKindData => 'Dados do app';

  @override
  String get appsRiskGreen => 'Seguro';

  @override
  String get appsRiskAmber => 'Revise';

  @override
  String get appsRiskRed => 'Bloqueado';

  @override
  String appsSelectionOne(Object size) {
    return '1 item · $size';
  }

  @override
  String appsSelectionOther(Object n, Object size) {
    return '$n itens · $size';
  }

  @override
  String get appsMove => 'Mover para a Lixeira';

  @override
  String appsConfirmTitle(Object name) {
    return 'Mover itens de $name?';
  }

  @override
  String appsConfirmMessage(Object selection) {
    return '$selection. Você pode restaurar pela Lixeira enquanto ela não for esvaziada.';
  }

  @override
  String appsMoved(Object size) {
    return '$size movidos para a Lixeira';
  }

  @override
  String get appsMovedNothing => 'Nada foi movido';

  @override
  String get appsSkippedBlocked => 'bloqueado pela proteção';

  @override
  String get appsSkippedAppOpen => 'o app está aberto, feche e tente de novo';

  @override
  String get appsSkippedFailed =>
      'o macOS não permitiu; se pedir senha, remova pelo Finder';

  @override
  String appsSkippedOne(Object why) {
    return '1 item ficou: $why.';
  }

  @override
  String appsSkippedOther(Object n, Object why) {
    return '$n itens ficaram: $why.';
  }

  @override
  String get folderAdd => 'Escolher pasta';

  @override
  String get folderReveal => 'Mostrar no Finder';

  @override
  String get folderPreview => 'Pré-visualizar';

  @override
  String get folderRemove => 'Remover da lista';

  @override
  String get accessTitle => 'Acesso total ao disco';

  @override
  String get accessHint =>
      'Opcional. Sem ele, o macOS esconde algumas pastas do app. Depois de permitir, pode ser preciso reabrir o Mac Clean.';

  @override
  String get accessGranted => 'Permitido';

  @override
  String get accessMissing => 'Não permitido';

  @override
  String get accessOpen => 'Abrir Ajustes';

  @override
  String get accessCheck => 'Verificar de novo';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonOk => 'Entendi';

  @override
  String get commonClose => 'Fechar';

  @override
  String get commonClearSearch => 'Limpar busca';

  @override
  String get commonPendingChangesOne => '1 alteração pendente';

  @override
  String commonPendingChangesOther(Object n) {
    return '$n alterações pendentes';
  }

  @override
  String commonErrorCode(Object code) {
    return 'Se persistir, informe o código $code.';
  }

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get failureStorage => 'Não foi possível acessar os dados do aparelho.';

  @override
  String get failureNetwork => 'Sem conexão. Tente de novo em instantes.';

  @override
  String get failureUnexpected => 'Algo deu errado. Tente de novo.';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsLanguagePortuguese => 'Português (Brasil)';

  @override
  String get settingsLanguageEnglish => 'English';
}
