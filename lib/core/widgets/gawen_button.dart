import 'package:material_ui/material_ui.dart';

import '../design_system/components/buttons/attenday_button.dart';

class GawenPrimaryButton extends StatelessWidget {
  const GawenPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) => AttendayButton(
    label: label,
    onPressed: onPressed,
    icon: icon,
    isLoading: isLoading,
    enabled: enabled,
  );
}

class GawenSecondaryButton extends StatelessWidget {
  const GawenSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) => AttendayButton(
    label: label,
    variant: AttendayButtonVariant.secondary,
    onPressed: onPressed,
    icon: icon,
    isLoading: isLoading,
    enabled: enabled,
  );
}

class GawenOutlinedButton extends StatelessWidget {
  const GawenOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) => AttendayButton(
    label: label,
    variant: AttendayButtonVariant.outlined,
    onPressed: onPressed,
    icon: icon,
    isLoading: isLoading,
    enabled: enabled,
  );
}

class GawenTextButton extends StatelessWidget {
  const GawenTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) => AttendayButton(
    label: label,
    variant: AttendayButtonVariant.text,
    onPressed: onPressed,
    icon: icon,
    isLoading: isLoading,
    enabled: enabled,
  );
}

class GawenDangerButton extends StatelessWidget {
  const GawenDangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) => AttendayButton(
    label: label,
    variant: AttendayButtonVariant.danger,
    onPressed: onPressed,
    icon: icon,
    isLoading: isLoading,
    enabled: enabled,
  );
}
