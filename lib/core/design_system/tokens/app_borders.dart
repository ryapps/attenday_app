import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppBorders {
  static const standardWidth = 1.0;
  static const emphasizedWidth = 1.5;
  static const focusWidth = 2.0;

  static const standard = BorderSide(
    color: AppColors.border,
    width: standardWidth,
  );
  static const emphasized = BorderSide(
    color: AppColors.border,
    width: emphasizedWidth,
  );
  static const focused = BorderSide(
    color: AppColors.primary,
    width: focusWidth,
  );
  static const error = BorderSide(color: AppColors.error, width: standardWidth);
  static const disabled = BorderSide(
    color: AppColors.disabled,
    width: standardWidth,
  );
}
