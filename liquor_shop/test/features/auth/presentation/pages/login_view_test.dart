import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquor_shop/features/auth/presentation/pages/login_view.dart';

import '../../../../support/test_helpers.dart';

void main() {
  testWidgets('LoginView renders the email and password fields', (tester) async {
    await pumpApp(tester, const LoginView());

    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('LoginView shows a snackbar when submitting empty fields', (tester) async {
    await pumpApp(tester, const LoginView());

    await tester.tap(find.text('LOGIN'));
    await tester.pump();

    expect(find.text('Please enter email and password'), findsOneWidget);
  });

  testWidgets('LoginView toggles password visibility', (tester) async {
    await pumpApp(tester, const LoginView());

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();

    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });
}
