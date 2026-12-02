import '../../l10n/l10n.dart';

/// User-facing strings shared by `core/widgets` and every feature.
/// Feature-specific copy lives in each feature's own `*_strings.dart`.
abstract final class CommonStrings {
  static const showPassword = 'Mostrar senha';
  static const hidePassword = 'Ocultar senha';
  static const back = 'Voltar';
  static String get cancel => L10n.current.commonCancel;
  static String get ok => L10n.current.commonOk;
  static String get close => L10n.current.commonClose;
  static const readOnlySeal = 'SOMENTE LEITURA';

  // Form fields
  static String counter(int length, int max) => '$length/$max';
  static const selectHint = 'Selecione uma opção';
  static const searchHint = 'Buscar';
  static const noResults = 'Nenhum resultado';
  static const apply = 'Aplicar';
  static const previousMonth = 'Mês anterior';
  static const nextMonth = 'Próximo mês';
  static const weekdayInitials = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];
  static const chooseDate = 'Escolher data';
  static const chooseTime = 'Escolher horário';
  static const dateHint = 'DD/MM/AAAA';
  static const timeHint = 'HH:MM';
  static const decrease = 'Diminuir';
  static const increase = 'Aumentar';
  static const addTag = 'Adicionar...';

  // Bars and search
  static String get clearSearch => L10n.current.commonClearSearch;
  static const sort = 'Ordenar';
  static String filtersOn(int n) => switch (n) {
    0 => 'Filtros',
    1 => 'Filtros, 1 ativo',
    _ => 'Filtros, $n ativos',
  };
  static String notifications(int n) => switch (n) {
    0 => 'Notificações',
    1 => 'Notificações, 1 nova',
    _ => 'Notificações, $n novas',
  };

  // Data, media and chat
  static const dragToReorder = 'Arrastar para reordenar';
  static String pageOf(int page, int total) => '$page de $total';
  static String share(String label, int percent) => '$label $percent%';
  static const send = 'Enviar';
  static const attach = 'Anexar';
  static const download = 'Baixar';
  static const read = 'Lido';

  static const favorite = 'Favoritar';
  static String rating(double v) =>
      'Avaliação ${v.toStringAsFixed(1).replaceAll('.', ',')} de 5';

  // Files
  static const openFile = 'Abrir arquivo';
  static const cancelUpload = 'Cancelar envio';
  static const waitingConnection = 'Aguardando conexão';
  static const removeFile = 'Remover';
  static const capture = 'Capturar';
  static String removePhoto(int n) => 'Remover foto $n';
  static String photo(int n) => 'Foto $n';
  static String range(String from, String to) => '$from – $to';

  // Feedback and states
  static String remove(String label) => 'Remover $label';
  static const offlineTitle = 'Você está offline';
  static const offlineMessage =
      'As alterações ficam salvas no aparelho e sincronizam quando a '
      'conexão voltar.';
  static String pendingChanges(int n) => n == 1
      ? L10n.current.commonPendingChangesOne
      : L10n.current.commonPendingChangesOther(n);
  static String errorCode(String code) => L10n.current.commonErrorCode(code);

  // Navigation
  static const moreActions = 'Mais ações';
  static const loading = 'Carregando';
  static String stepOf(int step, int total) => 'Passo $step de $total';
  static String stepPosition(int step, int total, String label) =>
      'Passo $step de $total: $label';
  static String get retry => L10n.current.commonRetry;
  static const genericError = 'Algo deu errado. Tente de novo em instantes.';
  static const offline = 'Sem conexão. Tente de novo em instantes.';
}
