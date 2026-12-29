import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Attenday tokens expose Figma values and shared typeface', () {
    expect(AppColors.primary, const Color(0xFF006BFA));
    expect(AppSpacing.screenHorizontal, 20);
    expect(AppRadius.sm, 6);
    expect(AppRadius.md, 10);
    expect(AppRadius.lg, 14);
    expect(AppTypography.fontFamily, 'PlusJakartaSans');
    expect(
      AttendayTheme.light.textTheme.bodyMedium?.fontFamily,
      AppTypography.fontFamily,
    );
  });

  test('Plus Jakarta Sans font and license are bundled locally', () async {
    final font = await rootBundle.load('assets/fonts/PlusJakartaSans-VF.ttf');
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');

    expect(font.lengthInBytes, greaterThan(0));
    expect(license, contains('SIL OPEN FONT LICENSE Version 1.1'));
  });

  testWidgets('button variants use the shared standard control height', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AttendayTheme.light,
        home: Scaffold(
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AttendayButton(label: 'Primary', onPressed: () {}),
              AttendayButton(
                label: 'Outlined',
                variant: AttendayButtonVariant.outlined,
                onPressed: () {},
              ),
              AttendayButton(
                label: 'Large',
                size: AttendayButtonSize.large,
                onPressed: () {},
              ),
              AttendayButton(
                label: 'Compact',
                size: AttendayButtonSize.compact,
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(FilledButton).at(0)).height, 48);
    expect(tester.getSize(find.byType(OutlinedButton)).height, 48);
    expect(tester.getSize(find.byType(FilledButton).at(1)).height, 56);
    expect(tester.getSize(find.byType(FilledButton).at(2)).height, 36);
  });

  testWidgets('standard text input is 48 px high', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AttendayTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AttendayTextInput(controller: controller, hint: 'Nama'),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(TextFormField)).height, 48);
  });

  testWidgets('large text input is 56 px high', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AttendayTheme.light,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AttendayTextInput(
              controller: controller,
              size: AttendayInputSize.large,
              hint: 'Nama',
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byType(TextFormField)).height, 56);
  });

  testWidgets('search input exposes a working clear action', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AttendayTheme.light,
        home: Scaffold(body: AttendaySearchInput(controller: controller)),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Jadwal');
    await tester.pump();

    expect(find.byTooltip('Hapus pencarian'), findsOneWidget);
    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();

    expect(controller.text, isEmpty);
    expect(find.byTooltip('Hapus pencarian'), findsNothing);
  });
}
