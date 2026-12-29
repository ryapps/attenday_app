import 'package:material_ui/material_ui.dart';

abstract final class AppShadows {
  static const level0 = <BoxShadow>[];
  static const level1 = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(23, 43, 77, 0.04),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
  static const level2 = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(23, 43, 77, 0.08),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
  static const level3 = <BoxShadow>[
    BoxShadow(
      color: Color.fromRGBO(23, 43, 77, 0.12),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
