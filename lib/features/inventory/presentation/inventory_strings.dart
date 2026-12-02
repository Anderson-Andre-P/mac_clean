import '../../../core/utils/risk_level.dart';
import '../../../core/utils/skip_reason.dart';
import '../domain/entities/inventory_item.dart';
import '../domain/entities/inventory_kind.dart';

/// User-facing copy of the inventory feature (pt-BR).
abstract final class InventoryStrings {
  static String title(InventoryKind kind) => switch (kind) {
    InventoryKind.projects => 'Projetos e builds',
    InventoryKind.packages => 'APKs e AABs',
    InventoryKind.emulators => 'Emuladores Android',
    InventoryKind.simulators => 'Simuladores iOS',
    InventoryKind.largeFiles => 'Arquivos grandes',
    InventoryKind.duplicates => 'Duplicados',
    InventoryKind.installers => 'Instaladores',
    InventoryKind.oldDownloads => 'Downloads antigos',
  };
  static String hint(InventoryKind kind) => switch (kind) {
    InventoryKind.projects =>
      'Pastas geradas (build, node_modules, Pods) dos seus projetos. '
          'Código-fonte, .git e chaves nunca entram.',
    InventoryKind.packages =>
      'Pacotes em Downloads, Mesa, Documentos e nas pastas de projetos. Confira '
          'se não é um release que você ainda usa.',
    InventoryKind.emulators =>
      'Apague o emulador inteiro, resete para o estado de fábrica ou limpe só o '
          'cache. Feche o emulador antes; o Android Studio não é necessário.',
    InventoryKind.simulators =>
      'Simuladores do Xcode, apagados pela ferramenta da Apple. Não vão para a '
          'Lixeira: a exclusão é definitiva. Feche o simulador antes.',
    InventoryKind.largeFiles =>
      'Arquivos pessoais a partir do tamanho escolhido em Configurações. A '
          'Biblioteca e repositórios ficam de fora.',
    InventoryKind.duplicates =>
      'Arquivos idênticos com 10 MB ou mais. A última cópia nunca é removida.',
    InventoryKind.installers =>
      'Arquivos .dmg, .pkg, .iso, .xip e .zip em Downloads, Mesa e '
          'Documentos. Um .zip pode guardar algo seu: confira antes.',
    InventoryKind.oldDownloads =>
      'Arquivos em Downloads sem alteração há mais tempo que o prazo escolhido '
          'em Configurações.',
  };
  static const oneByOne = 'Cada item é removido individualmente.';
  static const search = 'Procurar';
  static const searchAgain = 'Procurar de novo';
  static const searchingTitle = 'Varredura em andamento';
  static String searching(InventoryKind kind) =>
      'Procurando em ${title(kind)}. Isso pode levar alguns minutos e nada é '
      'removido nesta etapa.';
  static const removing = 'Removendo…';
  static const deletingMessage =
      'O simulador é conferido antes de ser apagado.';
  static const moving = 'Movendo para a Lixeira…';
  static const movingMessage = 'O item é conferido de novo antes de ir.';
  static const cancel = 'Cancelar';
  static const emptyTitle = 'Nada encontrado';
  static const emptyMessage = 'Não há nada para remover aqui.';
  static const noFolders = 'Escolha ao menos uma pasta para procurar projetos.';
  static const projectFolders = 'Pastas de projetos';
  static const failureTitle = 'Não deu certo';
  static const move = 'Mover para a Lixeira';

  static String summary(int n, String size) =>
      '${n == 1 ? '1 item' : '$n itens'} · $size';
  static String type(InventoryType type) => switch (type) {
    InventoryType.build => 'Build',
    InventoryType.dependencies => 'Dependências',
    InventoryType.package => 'Pacote Android',
    InventoryType.emulator => 'Emulador com dados',
    InventoryType.emulatorCache => 'Só o cache',
    InventoryType.emulatorData => 'Só os dados: volta ao estado de fábrica',
    InventoryType.simulator => 'Simulador com apps e dados',
    InventoryType.file => 'Arquivo',
    InventoryType.duplicate => 'Cópia',
    InventoryType.installer => 'Instalador',
    InventoryType.download => 'Download',
  };
  static String risk(RiskLevel risk) => switch (risk) {
    RiskLevel.green => 'Seguro',
    RiskLevel.amber => 'Revise',
    RiskLevel.red => 'Bloqueado',
  };
  static String modified(DateTime d) =>
      'alterado em ${'${d.day}'.padLeft(2, '0')}/'
      '${'${d.month}'.padLeft(2, '0')}/${d.year}';
  static const reset = 'Resetar emulador';
  static const deleteForever = 'Apagar definitivamente';
  static String action(InventoryItem item) => switch (item.type) {
    InventoryType.emulatorData => reset,
    InventoryType.simulator => deleteForever,
    _ => move,
  };
  static String confirmTitle(InventoryItem item) => switch (item.type) {
    InventoryType.emulatorData => 'Resetar "${item.name}"?',
    InventoryType.simulator => 'Apagar "${item.name}" para sempre?',
    _ => 'Mover "${item.name}"?',
  };
  static String confirmMessage(InventoryItem item, String size) {
    if (item.isPermanent) {
      return '$size. O simulador e os apps e dados dentro dele serão apagados '
          'para sempre. Não vão para a Lixeira e não é possível desfazer.';
    }
    final note = switch (item.type) {
      InventoryType.emulator =>
        'Os apps e dados dentro do emulador vão junto. ',
      InventoryType.emulatorData =>
        'Apps, contas, dados e snapshots voltam ao estado de fábrica na próxima '
            'abertura. O cartão SD e as configurações ficam. ',
      InventoryType.dependencies => 'Serão baixadas de novo quando precisar. ',
      InventoryType.build => 'Será gerado de novo no próximo build. ',
      _ => '',
    };
    return '$size. ${note}Você pode restaurar pela Lixeira enquanto ela não for '
        'esvaziada.';
  }

  static String done(InventoryItem item, String size) => switch (item.type) {
    InventoryType.emulatorData => 'Emulador resetado: $size na Lixeira',
    InventoryType.simulator => 'Simulador apagado: $size',
    _ => '$size movidos para a Lixeira',
  };
  static const notMoved = 'Nada foi removido';
  static String reason(SkipReason reason) => switch (reason) {
    SkipReason.blocked => 'Bloqueado pela proteção.',
    SkipReason.appOpen => 'Está aberto. Feche e tente de novo.',
    SkipReason.failed => 'O macOS não permitiu.',
  };
}
