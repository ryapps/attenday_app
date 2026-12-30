import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/design_system/components/forms/attenday_text_field.dart';
import 'package:frontend/core/design_system/tokens/app_colors.dart';
import 'package:frontend/core/design_system/tokens/app_dimensions.dart';
import 'package:frontend/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const fieldKey = ValueKey('test-attenday-field');

  testWidgets('default field matches dimensions, colors, and focus behavior', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: AttendayTextField(
                key: fieldKey,
                label: 'Work email',
                hintText: 'name@company.com',
                helperText: 'Use your work email address.',
              ),
            ),
          ),
        ),
      ),
    );

    expect(tester.getSize(_fieldBox()), const Size(360, 52));
    expect(_background(tester).color, AppColors.textFieldBackground);
    expect(
      tester.widget<ClipRRect>(_fieldBox()).borderRadius,
      BorderRadius.circular(24),
    );
    expect(find.text('Work email'), findsOneWidget);
    expect(find.text('name@company.com'), findsOneWidget);
    expect(find.text('Use your work email address.'), findsOneWidget);
    expect(_indicator(tester, AppColors.primary), findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(_indicator(tester, AppColors.primary), findsOneWidget);
    expect(
      tester.getSize(_indicator(tester, AppColors.primary)).height,
      AppDimensions.attendayTextFieldIndicatorHeight,
    );
    expect(find.text('Use your work email address.'), findsOneWidget);
  });

  testWidgets('external and form validation errors override success', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'morgan@attenday.com');
    addTearDown(controller.dispose);
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: Form(
                key: formKey,
                child: AttendayTextField(
                  key: fieldKey,
                  label: 'Work email',
                  controller: controller,
                  errorText: 'This email address is already in use.',
                  successMessage: 'Email address verified.',
                  validator: (_) => 'Form validation failed.',
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('This email address is already in use.'), findsOneWidget);
    expect(find.text('Email address verified.'), findsNothing);
    expect(_indicator(tester, AppColors.error), findsOneWidget);
    expect(controller.text, 'morgan@attenday.com');
  });

  testWidgets('form validator receives text entered after the field is built', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Form(
            key: formKey,
            child: AttendayTextField(
              key: fieldKey,
              label: 'Work email',
              controller: controller,
              validator: (value) => value?.contains('@') == true
                  ? null
                  : 'Enter a valid email address.',
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), 'user@example.com');
    expect(formKey.currentState!.validate(), isTrue);
    await tester.enterText(find.byType(TextField), 'not-an-email');
    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('success message shows a green status dot without underline', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: AttendayTextField(
                key: fieldKey,
                label: 'Work email',
                initialValue: 'morgan@attenday.com',
                successMessage: 'Email address verified.',
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Email address verified.'), findsOneWidget);
    expect(_indicator(tester, AppColors.primary), findsNothing);
    expect(_indicator(tester, AppColors.error), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(fieldKey),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is BoxDecoration &&
              (widget.decoration as BoxDecoration).color == AppColors.success,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(_indicator(tester, AppColors.primary), findsNothing);
  });

  testWidgets('password visibility toggles and disabled input is inert', (
    tester,
  ) async {
    const key = ValueKey('password-field');

    Widget buildField({required bool enabled}) => MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 360,
            child: AttendayTextField(
              key: key,
              label: 'Password',
              initialValue: 'password123',
              isPassword: true,
              enabled: enabled,
              errorText: 'Unavailable validation',
              successMessage: 'Should not be shown',
            ),
          ),
        ),
      ),
    );

    await tester.pumpWidget(buildField(enabled: true));
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isTrue,
    );
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField)).obscureText,
      isFalse,
    );

    await tester.pumpWidget(buildField(enabled: false));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(_indicator(tester, AppColors.primary), findsNothing);
    expect(_indicator(tester, AppColors.error), findsNothing);
    expect(find.text('Unavailable validation'), findsNothing);
    expect(find.text('Should not be shown'), findsNothing);
    expect(
      _background(tester, fieldKey: key).color,
      AppColors.textFieldDisabledBackground,
    );
  });

  testWidgets('supports input configuration and responsive full width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final inputFormatters = [FilteringTextInputFormatter.digitsOnly];
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AttendayTextField(
            key: fieldKey,
            label: 'Employee number',
            keyboardType: TextInputType.number,
            inputFormatters: inputFormatters,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            maxLength: 8,
            prefixIcon: Icons.badge_outlined,
            suffixIcon: Icons.clear,
            onSuffixPressed: () {},
          ),
        ),
      ),
    );

    expect(tester.getSize(_fieldBox()), const Size(320, 52));
    final textField = tester.widget<TextField>(find.byType(TextField));
    expect(textField.keyboardType, TextInputType.number);
    expect(textField.inputFormatters, inputFormatters);
    expect(textField.textCapitalization, TextCapitalization.characters);
    expect(textField.textInputAction, TextInputAction.done);
    expect(textField.maxLength, 8);
    expect(find.byType(IconButton), findsOneWidget);
  });

  testWidgets('does not dispose caller-provided controller or focus node', (
    tester,
  ) async {
    final controller = TextEditingController();
    final focusNode = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(focusNode.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AttendayTextField(
            label: 'Work email',
            controller: controller,
            focusNode: focusNode,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focusNode.hasFocus, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    controller.text = 'still owned by caller';
    focusNode.unfocus();
    expect(controller.text, 'still owned by caller');
    expect(focusNode.hasFocus, isFalse);
  });

  testWidgets('preview demonstrates both field types in all six states', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: _AttendayTextFieldPreview()),
      ),
    );
    await tester.pumpAndSettle();

    for (final state in [
      'Default',
      'Focused',
      'Filled',
      'Error',
      'Success',
      'Disabled',
    ]) {
      expect(find.text(state), findsOneWidget);
    }
    expect(find.text('Work email'), findsNWidgets(6));
    expect(find.text('Password'), findsNWidgets(6));
  });
}

Finder _fieldBox() => find.descendant(
  of: find.byKey(const ValueKey('test-attenday-field')),
  matching: find.byType(ClipRRect),
);

BoxDecoration _background(
  WidgetTester tester, {
  Key fieldKey = const ValueKey('test-attenday-field'),
}) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byKey(fieldKey),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as BoxDecoration;

Finder _indicator(WidgetTester tester, Color color) => find.descendant(
  of: find.byKey(const ValueKey('test-attenday-field')),
  matching: find.byWidgetPredicate(
    (widget) => widget is ColoredBox && widget.color == color,
  ),
);

class _AttendayTextFieldPreview extends StatelessWidget {
  const _AttendayTextFieldPreview();

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (title, email, password) in [
          (
            'Default',
            const AttendayTextField(
              label: 'Work email',
              hintText: 'name@company.com',
              helperText: 'Use your work email address.',
            ),
            const AttendayTextField(
              label: 'Password',
              hintText: 'Enter your password',
              helperText: 'Use at least 8 characters.',
              isPassword: true,
            ),
          ),
          (
            'Focused',
            const AttendayTextField(
              label: 'Work email',
              initialValue: 'morgan@attenday.com',
              helperText: 'Use your work email address.',
              autofocus: true,
              readOnly: true,
            ),
            const AttendayTextField(
              label: 'Password',
              initialValue: 'password',
              helperText: 'Use at least 8 characters.',
              isPassword: true,
              readOnly: true,
            ),
          ),
          (
            'Filled',
            const AttendayTextField(
              label: 'Work email',
              initialValue: 'morgan@attenday.com',
              helperText: 'Use your work email address.',
            ),
            const AttendayTextField(
              label: 'Password',
              initialValue: 'password',
              helperText: 'Use at least 8 characters.',
              isPassword: true,
            ),
          ),
          (
            'Error',
            const AttendayTextField(
              label: 'Work email',
              initialValue: 'morgan@attenday.com',
              errorText: 'This email address is already in use.',
            ),
            const AttendayTextField(
              label: 'Password',
              initialValue: 'password',
              errorText: "That password doesn't match. Try again.",
              isPassword: true,
            ),
          ),
          (
            'Success',
            const AttendayTextField(
              label: 'Work email',
              initialValue: 'morgan@attenday.com',
              successMessage: 'Email address verified.',
            ),
            const AttendayTextField(
              label: 'Password',
              initialValue: 'password',
              successMessage: 'Password meets requirements.',
              isPassword: true,
            ),
          ),
          (
            'Disabled',
            const AttendayTextField(
              label: 'Work email',
              initialValue: 'morgan@attenday.com',
              enabled: false,
            ),
            const AttendayTextField(
              label: 'Password',
              initialValue: 'password',
              enabled: false,
              isPassword: true,
            ),
          ),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title),
                const SizedBox(height: 8),
                email,
                const SizedBox(height: 16),
                password,
              ],
            ),
          ),
      ],
    ),
  );
}
