import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_formatter.dart';

class AttendanceMonthSelector extends StatelessWidget {
  const AttendanceMonthSelector({
    super.key,
    required this.month,
    required this.onChanged,
  });

  final DateTime month;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final currentMonth = DateTime.now();
    final selectedMonth = DateTime(month.year, month.month);
    final canMoveForward = selectedMonth.isBefore(
      DateTime(currentMonth.year, currentMonth.month),
    );
    return Row(
      children: [
        IconButton(
          key: const ValueKey('attendance-month-previous'),
          tooltip: 'Bulan sebelumnya',
          onPressed: () =>
              onChanged(DateTime(selectedMonth.year, selectedMonth.month - 1)),
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          icon: const Icon(CupertinoIcons.chevron_left),
        ),
        Expanded(
          child: Text(
            '${GawenDateFormatter.month(selectedMonth)} ${selectedMonth.year}',
            textAlign: TextAlign.center,
            style: GawenTextStyles.sectionTitle,
          ),
        ),
        IconButton(
          key: const ValueKey('attendance-month-next'),
          tooltip: 'Bulan berikutnya',
          onPressed: canMoveForward
              ? () => onChanged(
                  DateTime(selectedMonth.year, selectedMonth.month + 1),
                )
              : null,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          icon: const Icon(CupertinoIcons.chevron_right),
        ),
      ],
    );
  }
}
