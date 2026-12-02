import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
  ];

  /// No description provided for @welcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Boas-vindas ao Mac Clean'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Libere espaço com poucos cliques e sem surpresas.'**
  String get welcomeSubtitle;

  /// No description provided for @welcomePointTrash.
  ///
  /// In pt, this message translates to:
  /// **'Tudo vai para a Lixeira: você pode restaurar enquanto não a esvaziar.'**
  String get welcomePointTrash;

  /// No description provided for @welcomePointSafe.
  ///
  /// In pt, this message translates to:
  /// **'Código-fonte, .git e chaves nunca são removidos.'**
  String get welcomePointSafe;

  /// No description provided for @welcomePointPrivate.
  ///
  /// In pt, this message translates to:
  /// **'Nada sai do seu Mac: sem conta, sem internet e sem telemetria.'**
  String get welcomePointPrivate;

  /// No description provided for @welcomeStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get welcomeStart;

  /// No description provided for @cleanupHomeTitleMac.
  ///
  /// In pt, this message translates to:
  /// **'Início'**
  String get cleanupHomeTitleMac;

  /// No description provided for @cleanupHomeTitleDev.
  ///
  /// In pt, this message translates to:
  /// **'Caches de desenvolvimento'**
  String get cleanupHomeTitleDev;

  /// No description provided for @cleanupDiskTitle.
  ///
  /// In pt, this message translates to:
  /// **'Disco do Mac'**
  String get cleanupDiskTitle;

  /// No description provided for @cleanupDiskUsage.
  ///
  /// In pt, this message translates to:
  /// **'{used} usados de {total}'**
  String cleanupDiskUsage(Object used, Object total);

  /// No description provided for @cleanupDiskFreeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Livre'**
  String get cleanupDiskFreeLabel;

  /// No description provided for @cleanupDiskRest.
  ///
  /// In pt, this message translates to:
  /// **'macOS e outros'**
  String get cleanupDiskRest;

  /// No description provided for @cleanupDiskMeasuringRest.
  ///
  /// In pt, this message translates to:
  /// **'Ainda medindo'**
  String get cleanupDiskMeasuringRest;

  /// No description provided for @cleanupMeasuring.
  ///
  /// In pt, this message translates to:
  /// **'Medindo…'**
  String get cleanupMeasuring;

  /// No description provided for @cleanupNotMeasured.
  ///
  /// In pt, this message translates to:
  /// **'Não medido'**
  String get cleanupNotMeasured;

  /// No description provided for @cleanupDiskPartApps.
  ///
  /// In pt, this message translates to:
  /// **'Apps'**
  String get cleanupDiskPartApps;

  /// No description provided for @cleanupDiskPartDocuments.
  ///
  /// In pt, this message translates to:
  /// **'Documentos'**
  String get cleanupDiskPartDocuments;

  /// No description provided for @cleanupDiskPartMedia.
  ///
  /// In pt, this message translates to:
  /// **'Fotos, vídeos e músicas'**
  String get cleanupDiskPartMedia;

  /// No description provided for @cleanupDiskPartAppData.
  ///
  /// In pt, this message translates to:
  /// **'Dados de apps'**
  String get cleanupDiskPartAppData;

  /// No description provided for @cleanupDiskPartDevelopment.
  ///
  /// In pt, this message translates to:
  /// **'Desenvolvimento'**
  String get cleanupDiskPartDevelopment;

  /// No description provided for @cleanupReadyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pronto para procurar espaço'**
  String get cleanupReadyTitle;

  /// No description provided for @cleanupReadyMessageMac.
  ///
  /// In pt, this message translates to:
  /// **'Vamos analisar caches e registros da sua pasta Biblioteca. Nada é removido nesta etapa.'**
  String get cleanupReadyMessageMac;

  /// No description provided for @cleanupReadyMessageDev.
  ///
  /// In pt, this message translates to:
  /// **'Vamos analisar caches do Gradle, npm, CocoaPods, Android e Xcode. Nada é removido nesta etapa.'**
  String get cleanupReadyMessageDev;

  /// No description provided for @cleanupScan.
  ///
  /// In pt, this message translates to:
  /// **'Escanear agora'**
  String get cleanupScan;

  /// No description provided for @cleanupScanningTitle.
  ///
  /// In pt, this message translates to:
  /// **'Varredura em andamento'**
  String get cleanupScanningTitle;

  /// No description provided for @cleanupScanningMessage.
  ///
  /// In pt, this message translates to:
  /// **'Procurando espaço recuperável. Nada é removido nesta etapa.'**
  String get cleanupScanningMessage;

  /// No description provided for @cleanupCleaningMessage.
  ///
  /// In pt, this message translates to:
  /// **'Cada item é conferido de novo antes de ser movido.'**
  String get cleanupCleaningMessage;

  /// No description provided for @cleanupFoundSoFar.
  ///
  /// In pt, this message translates to:
  /// **'{size} encontrados até agora'**
  String cleanupFoundSoFar(Object size);

  /// No description provided for @cleanupCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get cleanupCancel;

  /// No description provided for @cleanupReviewTitle.
  ///
  /// In pt, this message translates to:
  /// **'Revisão'**
  String get cleanupReviewTitle;

  /// No description provided for @cleanupReviewHint.
  ///
  /// In pt, this message translates to:
  /// **'Só itens seguros vêm marcados. Tudo vai para a Lixeira e pode ser restaurado enquanto ela não for esvaziada.'**
  String get cleanupReviewHint;

  /// No description provided for @cleanupUnreadableOne.
  ///
  /// In pt, this message translates to:
  /// **'1 local não pôde ser lido por falta de permissão.'**
  String get cleanupUnreadableOne;

  /// No description provided for @cleanupUnreadableOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} locais não puderam ser lidos por falta de permissão.'**
  String cleanupUnreadableOther(Object n);

  /// No description provided for @cleanupEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu Mac está em ordem'**
  String get cleanupEmptyTitle;

  /// No description provided for @cleanupEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não encontramos itens seguros para remover.'**
  String get cleanupEmptyMessage;

  /// No description provided for @cleanupScanAgain.
  ///
  /// In pt, this message translates to:
  /// **'Escanear de novo'**
  String get cleanupScanAgain;

  /// No description provided for @cleanupClean.
  ///
  /// In pt, this message translates to:
  /// **'Limpar'**
  String get cleanupClean;

  /// No description provided for @cleanupCleanSelected.
  ///
  /// In pt, this message translates to:
  /// **'Limpar selecionados'**
  String get cleanupCleanSelected;

  /// No description provided for @cleanupCleanAllCachesMac.
  ///
  /// In pt, this message translates to:
  /// **'Limpar todos os caches'**
  String get cleanupCleanAllCachesMac;

  /// No description provided for @cleanupCleanAllCachesDev.
  ///
  /// In pt, this message translates to:
  /// **'Limpar todos os caches Dev'**
  String get cleanupCleanAllCachesDev;

  /// No description provided for @cleanupExpand.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar itens'**
  String get cleanupExpand;

  /// No description provided for @cleanupCollapse.
  ///
  /// In pt, this message translates to:
  /// **'Ocultar itens'**
  String get cleanupCollapse;

  /// No description provided for @cleanupItemsOne.
  ///
  /// In pt, this message translates to:
  /// **'1 item'**
  String get cleanupItemsOne;

  /// No description provided for @cleanupItemsOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} itens'**
  String cleanupItemsOther(Object n);

  /// No description provided for @cleanupSelectionOne.
  ///
  /// In pt, this message translates to:
  /// **'1 item · {size}'**
  String cleanupSelectionOne(Object size);

  /// No description provided for @cleanupSelectionOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} itens · {size}'**
  String cleanupSelectionOther(Object n, Object size);

  /// No description provided for @cleanupCategoryAppCaches.
  ///
  /// In pt, this message translates to:
  /// **'Caches de apps'**
  String get cleanupCategoryAppCaches;

  /// No description provided for @cleanupCategoryBrowserCaches.
  ///
  /// In pt, this message translates to:
  /// **'Cache de navegadores'**
  String get cleanupCategoryBrowserCaches;

  /// No description provided for @cleanupCategoryLogs.
  ///
  /// In pt, this message translates to:
  /// **'Logs'**
  String get cleanupCategoryLogs;

  /// No description provided for @cleanupCategoryDevCaches.
  ///
  /// In pt, this message translates to:
  /// **'Caches de desenvolvimento'**
  String get cleanupCategoryDevCaches;

  /// No description provided for @cleanupRiskGreen.
  ///
  /// In pt, this message translates to:
  /// **'Seguro'**
  String get cleanupRiskGreen;

  /// No description provided for @cleanupRiskAmber.
  ///
  /// In pt, this message translates to:
  /// **'Revise'**
  String get cleanupRiskAmber;

  /// No description provided for @cleanupRiskRed.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado'**
  String get cleanupRiskRed;

  /// No description provided for @cleanupConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mover {size} para a Lixeira?'**
  String cleanupConfirmTitle(Object size);

  /// No description provided for @cleanupConfirmAllTitleMac.
  ///
  /// In pt, this message translates to:
  /// **'Limpar todos os caches do Mac?'**
  String get cleanupConfirmAllTitleMac;

  /// No description provided for @cleanupConfirmAllTitleDev.
  ///
  /// In pt, this message translates to:
  /// **'Limpar todos os caches Dev?'**
  String get cleanupConfirmAllTitleDev;

  /// No description provided for @cleanupConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'{items}, {size} no total. Você pode restaurar tudo pela Lixeira enquanto ela não for esvaziada.'**
  String cleanupConfirmMessage(Object items, Object size);

  /// No description provided for @cleanupConfirmAllNoteMac.
  ///
  /// In pt, this message translates to:
  /// **'Caches de desenvolvimento não entram.'**
  String get cleanupConfirmAllNoteMac;

  /// No description provided for @cleanupConfirmAllNoteDev.
  ///
  /// In pt, this message translates to:
  /// **'Builds, projetos e emuladores não entram.'**
  String get cleanupConfirmAllNoteDev;

  /// No description provided for @cleanupConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a Lixeira'**
  String get cleanupConfirm;

  /// No description provided for @cleanupCleaning.
  ///
  /// In pt, this message translates to:
  /// **'Movendo para a Lixeira…'**
  String get cleanupCleaning;

  /// No description provided for @cleanupResultTitle.
  ///
  /// In pt, this message translates to:
  /// **'Limpeza concluída'**
  String get cleanupResultTitle;

  /// No description provided for @cleanupMoved.
  ///
  /// In pt, this message translates to:
  /// **'{size} movidos para a Lixeira'**
  String cleanupMoved(Object size);

  /// No description provided for @cleanupMovedNothing.
  ///
  /// In pt, this message translates to:
  /// **'Nada foi movido'**
  String get cleanupMovedNothing;

  /// No description provided for @cleanupTrashNote.
  ///
  /// In pt, this message translates to:
  /// **'O espaço só é liberado no disco quando você esvazia a Lixeira.'**
  String get cleanupTrashNote;

  /// No description provided for @cleanupOpenTrash.
  ///
  /// In pt, this message translates to:
  /// **'Abrir a Lixeira'**
  String get cleanupOpenTrash;

  /// No description provided for @cleanupBackToReview.
  ///
  /// In pt, this message translates to:
  /// **'Voltar à revisão'**
  String get cleanupBackToReview;

  /// No description provided for @cleanupBackHome.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get cleanupBackHome;

  /// No description provided for @cleanupSkippedTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível mover'**
  String get cleanupSkippedTitle;

  /// No description provided for @cleanupSkipReasonBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado pela proteção'**
  String get cleanupSkipReasonBlocked;

  /// No description provided for @cleanupSkipReasonAppOpen.
  ///
  /// In pt, this message translates to:
  /// **'O app ou processo está aberto. Feche e tente de novo'**
  String get cleanupSkipReasonAppOpen;

  /// No description provided for @cleanupSkipReasonFailed.
  ///
  /// In pt, this message translates to:
  /// **'O macOS não permitiu mover'**
  String get cleanupSkipReasonFailed;

  /// No description provided for @cleanupFailureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não deu certo'**
  String get cleanupFailureTitle;

  /// No description provided for @cleanupRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar de novo'**
  String get cleanupRetry;

  /// No description provided for @homeAppName.
  ///
  /// In pt, this message translates to:
  /// **'Mac Clean'**
  String get homeAppName;

  /// No description provided for @homeCleanup.
  ///
  /// In pt, this message translates to:
  /// **'Limpeza'**
  String get homeCleanup;

  /// No description provided for @homeApps.
  ///
  /// In pt, this message translates to:
  /// **'Aplicativos'**
  String get homeApps;

  /// No description provided for @homeFiles.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos'**
  String get homeFiles;

  /// No description provided for @homeSpaceMap.
  ///
  /// In pt, this message translates to:
  /// **'Mapa'**
  String get homeSpaceMap;

  /// No description provided for @homeDev.
  ///
  /// In pt, this message translates to:
  /// **'Dev'**
  String get homeDev;

  /// No description provided for @homeTabLarge.
  ///
  /// In pt, this message translates to:
  /// **'Grandes'**
  String get homeTabLarge;

  /// No description provided for @homeTabDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'Duplicados'**
  String get homeTabDuplicates;

  /// No description provided for @homeTabInstallers.
  ///
  /// In pt, this message translates to:
  /// **'Instaladores'**
  String get homeTabInstallers;

  /// No description provided for @homeTabDownloads.
  ///
  /// In pt, this message translates to:
  /// **'Downloads'**
  String get homeTabDownloads;

  /// No description provided for @homeTabCaches.
  ///
  /// In pt, this message translates to:
  /// **'Caches'**
  String get homeTabCaches;

  /// No description provided for @homeTabProjects.
  ///
  /// In pt, this message translates to:
  /// **'Projetos'**
  String get homeTabProjects;

  /// No description provided for @homeTabPackages.
  ///
  /// In pt, this message translates to:
  /// **'APKs'**
  String get homeTabPackages;

  /// No description provided for @homeTabEmulators.
  ///
  /// In pt, this message translates to:
  /// **'Emuladores'**
  String get homeTabEmulators;

  /// No description provided for @homeTabSimulators.
  ///
  /// In pt, this message translates to:
  /// **'Simuladores'**
  String get homeTabSimulators;

  /// No description provided for @homeSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get homeSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In pt, this message translates to:
  /// **'Aparência'**
  String get settingsAppearance;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In pt, this message translates to:
  /// **'Claro'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In pt, this message translates to:
  /// **'Escuro'**
  String get settingsThemeDark;

  /// No description provided for @settingsDevMode.
  ///
  /// In pt, this message translates to:
  /// **'Modo Dev'**
  String get settingsDevMode;

  /// No description provided for @settingsDevModeHint.
  ///
  /// In pt, this message translates to:
  /// **'Mostra a aba Dev, para limpar caches de ferramentas de programação.'**
  String get settingsDevModeHint;

  /// No description provided for @settingsLimits.
  ///
  /// In pt, this message translates to:
  /// **'Limites'**
  String get settingsLimits;

  /// No description provided for @settingsLargeLabel.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo grande a partir de'**
  String get settingsLargeLabel;

  /// No description provided for @settingsDownloadLabel.
  ///
  /// In pt, this message translates to:
  /// **'Download antigo depois de'**
  String get settingsDownloadLabel;

  /// No description provided for @settingsIdleLabel.
  ///
  /// In pt, this message translates to:
  /// **'Projeto parado depois de'**
  String get settingsIdleLabel;

  /// No description provided for @settingsMegabytes.
  ///
  /// In pt, this message translates to:
  /// **'{n} MB'**
  String settingsMegabytes(Object n);

  /// No description provided for @settingsGigabytes.
  ///
  /// In pt, this message translates to:
  /// **'{n} GB'**
  String settingsGigabytes(Object n);

  /// No description provided for @settingsDays.
  ///
  /// In pt, this message translates to:
  /// **'{n} dias'**
  String settingsDays(Object n);

  /// No description provided for @settingsProtectedFolders.
  ///
  /// In pt, this message translates to:
  /// **'Pastas protegidas'**
  String get settingsProtectedFolders;

  /// No description provided for @settingsProtectedHint.
  ///
  /// In pt, this message translates to:
  /// **'O app nunca remove nada destas pastas. Use também para ignorar projetos.'**
  String get settingsProtectedHint;

  /// No description provided for @settingsAbout.
  ///
  /// In pt, this message translates to:
  /// **'Sobre'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In pt, this message translates to:
  /// **'Versão {version} ({build})'**
  String settingsVersion(Object version, Object build);

  /// No description provided for @spaceMapTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mapa de espaço'**
  String get spaceMapTitle;

  /// No description provided for @spaceMapHint.
  ///
  /// In pt, this message translates to:
  /// **'Veja o que ocupa sua pasta. Esta tela só mostra; nada é removido aqui.'**
  String get spaceMapHint;

  /// No description provided for @spaceMapSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar por nome ou extensão nesta pasta'**
  String get spaceMapSearch;

  /// No description provided for @spaceMapNoMatch.
  ///
  /// In pt, this message translates to:
  /// **'Nada com esse nome nesta pasta.'**
  String get spaceMapNoMatch;

  /// No description provided for @spaceMapStart.
  ///
  /// In pt, this message translates to:
  /// **'Analisar'**
  String get spaceMapStart;

  /// No description provided for @spaceMapBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar'**
  String get spaceMapBack;

  /// No description provided for @spaceMapMeasuringTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mapeamento em andamento'**
  String get spaceMapMeasuringTitle;

  /// No description provided for @spaceMapMeasuringMessage.
  ///
  /// In pt, this message translates to:
  /// **'Medindo o tamanho de cada pasta. Nada é removido.'**
  String get spaceMapMeasuringMessage;

  /// No description provided for @spaceMapProgress.
  ///
  /// In pt, this message translates to:
  /// **'{done} de {total} itens medidos'**
  String spaceMapProgress(Object done, Object total);

  /// No description provided for @spaceMapStop.
  ///
  /// In pt, this message translates to:
  /// **'Parar e ver o que já foi medido'**
  String get spaceMapStop;

  /// No description provided for @spaceMapNotMeasured.
  ///
  /// In pt, this message translates to:
  /// **'Não medido'**
  String get spaceMapNotMeasured;

  /// No description provided for @spaceMapPartial.
  ///
  /// In pt, this message translates to:
  /// **'Parcial'**
  String get spaceMapPartial;

  /// No description provided for @spaceMapHome.
  ///
  /// In pt, this message translates to:
  /// **'Sua pasta'**
  String get spaceMapHome;

  /// No description provided for @spaceMapEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Pasta vazia'**
  String get spaceMapEmptyTitle;

  /// No description provided for @spaceMapEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não há nada aqui.'**
  String get spaceMapEmptyMessage;

  /// No description provided for @spaceMapFailureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível abrir'**
  String get spaceMapFailureTitle;

  /// No description provided for @spaceMapOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir'**
  String get spaceMapOpen;

  /// No description provided for @inventoryTitleProjects.
  ///
  /// In pt, this message translates to:
  /// **'Projetos e builds'**
  String get inventoryTitleProjects;

  /// No description provided for @inventoryTitlePackages.
  ///
  /// In pt, this message translates to:
  /// **'APKs e AABs'**
  String get inventoryTitlePackages;

  /// No description provided for @inventoryTitleEmulators.
  ///
  /// In pt, this message translates to:
  /// **'Emuladores Android'**
  String get inventoryTitleEmulators;

  /// No description provided for @inventoryTitleSimulators.
  ///
  /// In pt, this message translates to:
  /// **'Simuladores iOS'**
  String get inventoryTitleSimulators;

  /// No description provided for @inventoryTitleLargeFiles.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos grandes'**
  String get inventoryTitleLargeFiles;

  /// No description provided for @inventoryTitleDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'Duplicados'**
  String get inventoryTitleDuplicates;

  /// No description provided for @inventoryTitleInstallers.
  ///
  /// In pt, this message translates to:
  /// **'Instaladores'**
  String get inventoryTitleInstallers;

  /// No description provided for @inventoryTitleOldDownloads.
  ///
  /// In pt, this message translates to:
  /// **'Downloads antigos'**
  String get inventoryTitleOldDownloads;

  /// No description provided for @inventoryHintProjects.
  ///
  /// In pt, this message translates to:
  /// **'Pastas geradas (build, node_modules, Pods) dos seus projetos. Código-fonte, .git e chaves nunca entram.'**
  String get inventoryHintProjects;

  /// No description provided for @inventoryHintPackages.
  ///
  /// In pt, this message translates to:
  /// **'Pacotes em Downloads, Mesa, Documentos e nas pastas de projetos. Confira se não é um release que você ainda usa.'**
  String get inventoryHintPackages;

  /// No description provided for @inventoryHintEmulators.
  ///
  /// In pt, this message translates to:
  /// **'Apague o emulador inteiro, resete para o estado de fábrica ou limpe só o cache. Feche o emulador antes; o Android Studio não é necessário.'**
  String get inventoryHintEmulators;

  /// No description provided for @inventoryHintSimulators.
  ///
  /// In pt, this message translates to:
  /// **'Simuladores do Xcode, apagados pela ferramenta da Apple. Não vão para a Lixeira: a exclusão é definitiva. Feche o simulador antes.'**
  String get inventoryHintSimulators;

  /// No description provided for @inventoryHintLargeFiles.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos pessoais a partir do tamanho escolhido em Configurações. A Biblioteca e repositórios ficam de fora.'**
  String get inventoryHintLargeFiles;

  /// No description provided for @inventoryHintDuplicates.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos idênticos com 10 MB ou mais. A última cópia nunca é removida.'**
  String get inventoryHintDuplicates;

  /// No description provided for @inventoryHintInstallers.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos .dmg, .pkg, .iso, .xip e .zip em Downloads, Mesa e Documentos. Um .zip pode guardar algo seu: confira antes.'**
  String get inventoryHintInstallers;

  /// No description provided for @inventoryHintOldDownloads.
  ///
  /// In pt, this message translates to:
  /// **'Arquivos em Downloads sem alteração há mais tempo que o prazo escolhido em Configurações.'**
  String get inventoryHintOldDownloads;

  /// No description provided for @inventoryOneByOne.
  ///
  /// In pt, this message translates to:
  /// **'Cada item é removido individualmente.'**
  String get inventoryOneByOne;

  /// No description provided for @inventorySearch.
  ///
  /// In pt, this message translates to:
  /// **'Procurar'**
  String get inventorySearch;

  /// No description provided for @inventorySearchAgain.
  ///
  /// In pt, this message translates to:
  /// **'Procurar de novo'**
  String get inventorySearchAgain;

  /// No description provided for @inventorySearchingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Varredura em andamento'**
  String get inventorySearchingTitle;

  /// No description provided for @inventorySearching.
  ///
  /// In pt, this message translates to:
  /// **'Procurando em {title}. Isso pode levar alguns minutos e nada é removido nesta etapa.'**
  String inventorySearching(Object title);

  /// No description provided for @inventoryRemoving.
  ///
  /// In pt, this message translates to:
  /// **'Removendo…'**
  String get inventoryRemoving;

  /// No description provided for @inventoryDeletingMessage.
  ///
  /// In pt, this message translates to:
  /// **'O simulador é conferido antes de ser apagado.'**
  String get inventoryDeletingMessage;

  /// No description provided for @inventoryMoving.
  ///
  /// In pt, this message translates to:
  /// **'Movendo para a Lixeira…'**
  String get inventoryMoving;

  /// No description provided for @inventoryMovingMessage.
  ///
  /// In pt, this message translates to:
  /// **'O item é conferido de novo antes de ir.'**
  String get inventoryMovingMessage;

  /// No description provided for @inventoryCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get inventoryCancel;

  /// No description provided for @inventoryEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nada encontrado'**
  String get inventoryEmptyTitle;

  /// No description provided for @inventoryEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não há nada para remover aqui.'**
  String get inventoryEmptyMessage;

  /// No description provided for @inventoryNoFolders.
  ///
  /// In pt, this message translates to:
  /// **'Escolha ao menos uma pasta para procurar projetos.'**
  String get inventoryNoFolders;

  /// No description provided for @inventoryProjectFolders.
  ///
  /// In pt, this message translates to:
  /// **'Pastas de projetos'**
  String get inventoryProjectFolders;

  /// No description provided for @inventoryFailureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não deu certo'**
  String get inventoryFailureTitle;

  /// No description provided for @inventoryMove.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a Lixeira'**
  String get inventoryMove;

  /// No description provided for @inventorySummaryOne.
  ///
  /// In pt, this message translates to:
  /// **'1 item · {size}'**
  String inventorySummaryOne(Object size);

  /// No description provided for @inventorySummaryOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} itens · {size}'**
  String inventorySummaryOther(Object n, Object size);

  /// No description provided for @inventoryTypeBuild.
  ///
  /// In pt, this message translates to:
  /// **'Build'**
  String get inventoryTypeBuild;

  /// No description provided for @inventoryTypeDependencies.
  ///
  /// In pt, this message translates to:
  /// **'Dependências'**
  String get inventoryTypeDependencies;

  /// No description provided for @inventoryTypePackage.
  ///
  /// In pt, this message translates to:
  /// **'Pacote Android'**
  String get inventoryTypePackage;

  /// No description provided for @inventoryTypeEmulator.
  ///
  /// In pt, this message translates to:
  /// **'Emulador com dados'**
  String get inventoryTypeEmulator;

  /// No description provided for @inventoryTypeEmulatorCache.
  ///
  /// In pt, this message translates to:
  /// **'Só o cache'**
  String get inventoryTypeEmulatorCache;

  /// No description provided for @inventoryTypeEmulatorData.
  ///
  /// In pt, this message translates to:
  /// **'Só os dados: volta ao estado de fábrica'**
  String get inventoryTypeEmulatorData;

  /// No description provided for @inventoryTypeSimulator.
  ///
  /// In pt, this message translates to:
  /// **'Simulador com apps e dados'**
  String get inventoryTypeSimulator;

  /// No description provided for @inventoryTypeFile.
  ///
  /// In pt, this message translates to:
  /// **'Arquivo'**
  String get inventoryTypeFile;

  /// No description provided for @inventoryTypeDuplicate.
  ///
  /// In pt, this message translates to:
  /// **'Cópia'**
  String get inventoryTypeDuplicate;

  /// No description provided for @inventoryTypeInstaller.
  ///
  /// In pt, this message translates to:
  /// **'Instalador'**
  String get inventoryTypeInstaller;

  /// No description provided for @inventoryTypeDownload.
  ///
  /// In pt, this message translates to:
  /// **'Download'**
  String get inventoryTypeDownload;

  /// No description provided for @inventoryRiskGreen.
  ///
  /// In pt, this message translates to:
  /// **'Seguro'**
  String get inventoryRiskGreen;

  /// No description provided for @inventoryRiskAmber.
  ///
  /// In pt, this message translates to:
  /// **'Revise'**
  String get inventoryRiskAmber;

  /// No description provided for @inventoryRiskRed.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado'**
  String get inventoryRiskRed;

  /// No description provided for @inventoryModifiedOn.
  ///
  /// In pt, this message translates to:
  /// **'alterado em {day}/{month}/{year}'**
  String inventoryModifiedOn(Object day, Object month, Object year);

  /// No description provided for @inventoryReset.
  ///
  /// In pt, this message translates to:
  /// **'Resetar emulador'**
  String get inventoryReset;

  /// No description provided for @inventoryDeleteForever.
  ///
  /// In pt, this message translates to:
  /// **'Apagar definitivamente'**
  String get inventoryDeleteForever;

  /// No description provided for @inventoryConfirmTitleEmulatorData.
  ///
  /// In pt, this message translates to:
  /// **'Resetar \"{name}\"?'**
  String inventoryConfirmTitleEmulatorData(Object name);

  /// No description provided for @inventoryConfirmTitleSimulator.
  ///
  /// In pt, this message translates to:
  /// **'Apagar \"{name}\" para sempre?'**
  String inventoryConfirmTitleSimulator(Object name);

  /// No description provided for @inventoryConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mover \"{name}\"?'**
  String inventoryConfirmTitle(Object name);

  /// No description provided for @inventoryConfirmSimulator.
  ///
  /// In pt, this message translates to:
  /// **'{size}. O simulador e os apps e dados dentro dele serão apagados para sempre. Não vão para a Lixeira e não é possível desfazer.'**
  String inventoryConfirmSimulator(Object size);

  /// No description provided for @inventoryConfirmMessageEmulator.
  ///
  /// In pt, this message translates to:
  /// **'Os apps e dados dentro do emulador vão junto. '**
  String get inventoryConfirmMessageEmulator;

  /// No description provided for @inventoryConfirmMessageEmulatorData.
  ///
  /// In pt, this message translates to:
  /// **'Apps, contas, dados e snapshots voltam ao estado de fábrica na próxima abertura. O cartão SD e as configurações ficam. '**
  String get inventoryConfirmMessageEmulatorData;

  /// No description provided for @inventoryConfirmMessageDependencies.
  ///
  /// In pt, this message translates to:
  /// **'Serão baixadas de novo quando precisar. '**
  String get inventoryConfirmMessageDependencies;

  /// No description provided for @inventoryConfirmMessageBuild.
  ///
  /// In pt, this message translates to:
  /// **'Será gerado de novo no próximo build. '**
  String get inventoryConfirmMessageBuild;

  /// No description provided for @inventoryConfirmMove.
  ///
  /// In pt, this message translates to:
  /// **'{size}. {note}Você pode restaurar pela Lixeira enquanto ela não for esvaziada.'**
  String inventoryConfirmMove(Object size, Object note);

  /// No description provided for @inventoryDoneEmulatorData.
  ///
  /// In pt, this message translates to:
  /// **'Emulador resetado: {size} na Lixeira'**
  String inventoryDoneEmulatorData(Object size);

  /// No description provided for @inventoryDoneSimulator.
  ///
  /// In pt, this message translates to:
  /// **'Simulador apagado: {size}'**
  String inventoryDoneSimulator(Object size);

  /// No description provided for @inventoryDone.
  ///
  /// In pt, this message translates to:
  /// **'{size} movidos para a Lixeira'**
  String inventoryDone(Object size);

  /// No description provided for @inventoryNotMoved.
  ///
  /// In pt, this message translates to:
  /// **'Nada foi removido'**
  String get inventoryNotMoved;

  /// No description provided for @inventoryReasonBlocked.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado pela proteção.'**
  String get inventoryReasonBlocked;

  /// No description provided for @inventoryReasonAppOpen.
  ///
  /// In pt, this message translates to:
  /// **'Está aberto. Feche e tente de novo.'**
  String get inventoryReasonAppOpen;

  /// No description provided for @inventoryReasonFailed.
  ///
  /// In pt, this message translates to:
  /// **'O macOS não permitiu.'**
  String get inventoryReasonFailed;

  /// No description provided for @appsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Aplicativos'**
  String get appsTitle;

  /// No description provided for @appsSummaryOne.
  ///
  /// In pt, this message translates to:
  /// **'1 app · {size}'**
  String appsSummaryOne(Object size);

  /// No description provided for @appsSummaryOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} apps · {size}'**
  String appsSummaryOther(Object n, Object size);

  /// No description provided for @appsSearch.
  ///
  /// In pt, this message translates to:
  /// **'Buscar aplicativo'**
  String get appsSearch;

  /// No description provided for @appsNoMatch.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum aplicativo com esse nome.'**
  String get appsNoMatch;

  /// No description provided for @appsMeasuring.
  ///
  /// In pt, this message translates to:
  /// **'Calculando…'**
  String get appsMeasuring;

  /// No description provided for @appsSystem.
  ///
  /// In pt, this message translates to:
  /// **'Vem com o macOS ou não pode ser removido'**
  String get appsSystem;

  /// No description provided for @appsClearCache.
  ///
  /// In pt, this message translates to:
  /// **'Limpar cache'**
  String get appsClearCache;

  /// No description provided for @appsUninstall.
  ///
  /// In pt, this message translates to:
  /// **'Desinstalar'**
  String get appsUninstall;

  /// No description provided for @appsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum app encontrado'**
  String get appsEmptyTitle;

  /// No description provided for @appsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Não há apps na pasta Aplicativos.'**
  String get appsEmptyMessage;

  /// No description provided for @appsReload.
  ///
  /// In pt, this message translates to:
  /// **'Atualizar'**
  String get appsReload;

  /// No description provided for @appsFailureTitle.
  ///
  /// In pt, this message translates to:
  /// **'Não deu certo'**
  String get appsFailureTitle;

  /// No description provided for @appsSizes.
  ///
  /// In pt, this message translates to:
  /// **'App {app} · Dados e caches {other}'**
  String appsSizes(Object app, Object other);

  /// No description provided for @appsLastUsedUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Último uso desconhecido'**
  String get appsLastUsedUnknown;

  /// No description provided for @appsUsedToday.
  ///
  /// In pt, this message translates to:
  /// **'Usado hoje'**
  String get appsUsedToday;

  /// No description provided for @appsUsedYesterday.
  ///
  /// In pt, this message translates to:
  /// **'Usado ontem'**
  String get appsUsedYesterday;

  /// No description provided for @appsUsedDays.
  ///
  /// In pt, this message translates to:
  /// **'Usado há {days} dias'**
  String appsUsedDays(Object days);

  /// No description provided for @appsUsedMonth.
  ///
  /// In pt, this message translates to:
  /// **'Usado há 1 mês'**
  String get appsUsedMonth;

  /// No description provided for @appsUsedMonths.
  ///
  /// In pt, this message translates to:
  /// **'Usado há {n} meses'**
  String appsUsedMonths(Object n);

  /// No description provided for @appsUsedYear.
  ///
  /// In pt, this message translates to:
  /// **'Usado há 1 ano'**
  String get appsUsedYear;

  /// No description provided for @appsUsedYears.
  ///
  /// In pt, this message translates to:
  /// **'Usado há {n} anos'**
  String appsUsedYears(Object n);

  /// No description provided for @appsUninstallTitle.
  ///
  /// In pt, this message translates to:
  /// **'Desinstalar {name}'**
  String appsUninstallTitle(Object name);

  /// No description provided for @appsBack.
  ///
  /// In pt, this message translates to:
  /// **'Voltar aos apps'**
  String get appsBack;

  /// No description provided for @appsHint.
  ///
  /// In pt, this message translates to:
  /// **'Dados e preferências não vêm marcados. Marque um a um se quiser remover tudo. Apps que exigem senha devem ser removidos pelo Finder.'**
  String get appsHint;

  /// No description provided for @appsKindApp.
  ///
  /// In pt, this message translates to:
  /// **'Aplicativo'**
  String get appsKindApp;

  /// No description provided for @appsKindCache.
  ///
  /// In pt, this message translates to:
  /// **'Cache'**
  String get appsKindCache;

  /// No description provided for @appsKindLogs.
  ///
  /// In pt, this message translates to:
  /// **'Logs'**
  String get appsKindLogs;

  /// No description provided for @appsKindSavedState.
  ///
  /// In pt, this message translates to:
  /// **'Estado das janelas'**
  String get appsKindSavedState;

  /// No description provided for @appsKindPreferences.
  ///
  /// In pt, this message translates to:
  /// **'Preferências'**
  String get appsKindPreferences;

  /// No description provided for @appsKindData.
  ///
  /// In pt, this message translates to:
  /// **'Dados do app'**
  String get appsKindData;

  /// No description provided for @appsRiskGreen.
  ///
  /// In pt, this message translates to:
  /// **'Seguro'**
  String get appsRiskGreen;

  /// No description provided for @appsRiskAmber.
  ///
  /// In pt, this message translates to:
  /// **'Revise'**
  String get appsRiskAmber;

  /// No description provided for @appsRiskRed.
  ///
  /// In pt, this message translates to:
  /// **'Bloqueado'**
  String get appsRiskRed;

  /// No description provided for @appsSelectionOne.
  ///
  /// In pt, this message translates to:
  /// **'1 item · {size}'**
  String appsSelectionOne(Object size);

  /// No description provided for @appsSelectionOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} itens · {size}'**
  String appsSelectionOther(Object n, Object size);

  /// No description provided for @appsMove.
  ///
  /// In pt, this message translates to:
  /// **'Mover para a Lixeira'**
  String get appsMove;

  /// No description provided for @appsConfirmTitle.
  ///
  /// In pt, this message translates to:
  /// **'Mover itens de {name}?'**
  String appsConfirmTitle(Object name);

  /// No description provided for @appsConfirmMessage.
  ///
  /// In pt, this message translates to:
  /// **'{selection}. Você pode restaurar pela Lixeira enquanto ela não for esvaziada.'**
  String appsConfirmMessage(Object selection);

  /// No description provided for @appsMoved.
  ///
  /// In pt, this message translates to:
  /// **'{size} movidos para a Lixeira'**
  String appsMoved(Object size);

  /// No description provided for @appsMovedNothing.
  ///
  /// In pt, this message translates to:
  /// **'Nada foi movido'**
  String get appsMovedNothing;

  /// No description provided for @appsSkippedBlocked.
  ///
  /// In pt, this message translates to:
  /// **'bloqueado pela proteção'**
  String get appsSkippedBlocked;

  /// No description provided for @appsSkippedAppOpen.
  ///
  /// In pt, this message translates to:
  /// **'o app está aberto, feche e tente de novo'**
  String get appsSkippedAppOpen;

  /// No description provided for @appsSkippedFailed.
  ///
  /// In pt, this message translates to:
  /// **'o macOS não permitiu; se pedir senha, remova pelo Finder'**
  String get appsSkippedFailed;

  /// No description provided for @appsSkippedOne.
  ///
  /// In pt, this message translates to:
  /// **'1 item ficou: {why}.'**
  String appsSkippedOne(Object why);

  /// No description provided for @appsSkippedOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} itens ficaram: {why}.'**
  String appsSkippedOther(Object n, Object why);

  /// No description provided for @folderAdd.
  ///
  /// In pt, this message translates to:
  /// **'Escolher pasta'**
  String get folderAdd;

  /// No description provided for @folderReveal.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar no Finder'**
  String get folderReveal;

  /// No description provided for @folderPreview.
  ///
  /// In pt, this message translates to:
  /// **'Pré-visualizar'**
  String get folderPreview;

  /// No description provided for @folderRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover da lista'**
  String get folderRemove;

  /// No description provided for @accessTitle.
  ///
  /// In pt, this message translates to:
  /// **'Acesso total ao disco'**
  String get accessTitle;

  /// No description provided for @accessHint.
  ///
  /// In pt, this message translates to:
  /// **'Opcional. Sem ele, o macOS esconde algumas pastas do app. Depois de permitir, pode ser preciso reabrir o Mac Clean.'**
  String get accessHint;

  /// No description provided for @accessGranted.
  ///
  /// In pt, this message translates to:
  /// **'Permitido'**
  String get accessGranted;

  /// No description provided for @accessMissing.
  ///
  /// In pt, this message translates to:
  /// **'Não permitido'**
  String get accessMissing;

  /// No description provided for @accessOpen.
  ///
  /// In pt, this message translates to:
  /// **'Abrir Ajustes'**
  String get accessOpen;

  /// No description provided for @accessCheck.
  ///
  /// In pt, this message translates to:
  /// **'Verificar de novo'**
  String get accessCheck;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonOk.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get commonOk;

  /// No description provided for @commonClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get commonClose;

  /// No description provided for @commonClearSearch.
  ///
  /// In pt, this message translates to:
  /// **'Limpar busca'**
  String get commonClearSearch;

  /// No description provided for @commonPendingChangesOne.
  ///
  /// In pt, this message translates to:
  /// **'1 alteração pendente'**
  String get commonPendingChangesOne;

  /// No description provided for @commonPendingChangesOther.
  ///
  /// In pt, this message translates to:
  /// **'{n} alterações pendentes'**
  String commonPendingChangesOther(Object n);

  /// No description provided for @commonErrorCode.
  ///
  /// In pt, this message translates to:
  /// **'Se persistir, informe o código {code}.'**
  String commonErrorCode(Object code);

  /// No description provided for @commonRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get commonRetry;

  /// No description provided for @failureStorage.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível acessar os dados do aparelho.'**
  String get failureStorage;

  /// No description provided for @failureNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão. Tente de novo em instantes.'**
  String get failureNetwork;

  /// No description provided for @failureUnexpected.
  ///
  /// In pt, this message translates to:
  /// **'Algo deu errado. Tente de novo.'**
  String get failureUnexpected;

  /// No description provided for @settingsLanguage.
  ///
  /// In pt, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In pt, this message translates to:
  /// **'Sistema'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguagePortuguese.
  ///
  /// In pt, this message translates to:
  /// **'Português (Brasil)'**
  String get settingsLanguagePortuguese;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In pt, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
