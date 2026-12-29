import 'package:material_ui/material_ui.dart';

import '../design_system/components/badges/attenday_status_badge.dart';

enum GawenStatus { pending, active, approved, rejected, inactive }

class GawenStatusBadge extends StatelessWidget {
  const GawenStatusBadge({
    super.key,
    required this.status,
    this.label,
    this.icon,
  });

  final GawenStatus status;
  final String? label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (defaultLabel, tone) = switch (status) {
      GawenStatus.pending => (
        'Menunggu persetujuan',
        AttendayStatusTone.warning,
      ),
      GawenStatus.active => ('Aktif', AttendayStatusTone.success),
      GawenStatus.approved => ('Disetujui', AttendayStatusTone.success),
      GawenStatus.rejected => ('Ditolak', AttendayStatusTone.error),
      GawenStatus.inactive => ('Nonaktif', AttendayStatusTone.neutral),
    };
    return AttendayStatusBadge(
      label: label ?? defaultLabel,
      tone: tone,
      icon: icon,
    );
  }
}
