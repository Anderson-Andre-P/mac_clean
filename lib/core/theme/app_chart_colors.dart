import 'package:material_ui/material_ui.dart';

/// Categorical colours of charts, always used in this order. Chosen per theme
/// and checked for colour-blind separation; the legend names every one.
abstract final class AppChartColors {
  static const light = [
    Color(0xFF2A78D6),
    Color(0xFFEB6834),
    Color(0xFF1BAF7A),
    Color(0xFF8A4FD0),
    Color(0xFFEDA100),
  ];

  static const dark = [
    Color(0xFF3987E5),
    Color(0xFFD95926),
    Color(0xFF199E70),
    Color(0xFF9D6BE0),
    Color(0xFFC98500),
  ];

  static List<Color> of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
