/// User-facing copy of the space map (pt-BR).
abstract final class SpaceMapStrings {
  static const title = 'Mapa de espaço';
  static const hint =
      'Veja o que ocupa sua pasta. Esta tela só mostra; nada é removido aqui.';
  static const search = 'Buscar por nome ou extensão nesta pasta';
  static const noMatch = 'Nada com esse nome nesta pasta.';
  static const start = 'Analisar';
  static const back = 'Voltar';
  static const measuringTitle = 'Mapeamento em andamento';
  static const measuringMessage =
      'Medindo o tamanho de cada pasta. Nada é removido.';
  static String progress(int done, int total) =>
      '$done de $total itens medidos';
  static const stop = 'Parar e ver o que já foi medido';
  static const notMeasured = 'Não medido';
  static const partial = 'Parcial';
  static const home = 'Sua pasta';
  static const emptyTitle = 'Pasta vazia';
  static const emptyMessage = 'Não há nada aqui.';
  static const failureTitle = 'Não foi possível abrir';
  static const open = 'Abrir';
}
