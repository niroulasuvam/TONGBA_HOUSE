import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquor_shop/features/auth/presentation/pages/signup_view.dart';

import '../../../../support/test_helpers.dart';

void main() {
  testWidgets('SignupView renders every form field', (tester) async {
    await pumpApp(tester, const SignupView());

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('REGISTER'), findsOneWidget);
  });

  testWidgets('SignupView shows a snackbar when required fields are empty', (tester) async {
    await pumpApp(tester, const SignupView());

    await tester.ensureVisible(find.text('REGISTER'));
    await tester.tap(find.text('REGISTER'));
    await tester.pump();

    expect(find.text('Please fill all fields'), findsOneWidget);
  });

  testWidgets('SignupView shows a snackbar when passwords do not match', (tester) async {
    await pumpApp(tester, const SignupView());

    await tester.enterText(find.widgetWithText(TextField, 'Jane Doe'), 'Jane Doe');
    await tester.enterText(find.widgetWithText(TextField, 'something@example.com'), 'jane@example.com');
    final passwordFields = find.widgetWithText(TextField, '••••••••');
    await tester.enterText(passwordFields.at(0), 'password1');
    await tester.enterText(passwordFields.at(1), 'password2');
    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.ensureVisible(find.text('REGISTER'));
    await tester.tap(find.text('REGISTER'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
