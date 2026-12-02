import 'package:flutter/widgets.dart';

import '../domain/entities/inventory_item.dart';

/// Keys the widget tests use.
abstract final class InventoryKeys {
  static Key remove(InventoryItem i) =>
      ValueKey('inventory-${i.type.name}-${i.path}');
  static const empty = ValueKey('inventory-empty');
  static const search = ValueKey('inventory-search');
  static const cancel = ValueKey('inventory-cancel');
}
