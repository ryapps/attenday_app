import 'package:material_ui/material_ui.dart';

import '../design_system/tokens/app_borders.dart';
import '../design_system/tokens/app_colors.dart';
import '../design_system/tokens/app_radius.dart';
import '../design_system/tokens/app_spacing.dart';
import '../design_system/tokens/app_typography.dart';
import '../theme/app_theme.dart';
import 'gawen_button.dart';
import 'gawen_text.dart';

class GawenRequestError extends StatelessWidget {
  const GawenRequestError({
    super.key,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Coba lagi',
  });

  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.cardCompactPadding),
    margin: const EdgeInsets.only(top: AppSpacing.space4),
    decoration: BoxDecoration(
      color: GawenColors.errorSoft,
      border: Border.fromBorderSide(AppBorders.error),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, color: GawenColors.error, size: 19),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: GawenBodyText(
                message,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.errorInk,
                ),
              ),
            ),
          ],
        ),
        if (onRetry != null)
          Align(
            alignment: Alignment.centerRight,
            child: GawenTextButton(label: retryLabel, onPressed: onRetry),
          ),
      ],
    ),
  );
}

typedef RequestError = GawenRequestError;
