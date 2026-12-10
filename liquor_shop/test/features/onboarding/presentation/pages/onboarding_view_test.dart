import 'package:flutter_test/flutter_test.dart';
import 'package:liquor_shop/features/onboarding/presentation/pages/onboarding_view.dart';

import '../../../../support/test_helpers.dart';

void main() {
  testWidgets('OnboardingView renders the first slide', (tester) async {
    await pumpApp(tester, const OnboardingView());

    expect(find.text('Curated Collections'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('OnboardingView advances to the next slide on Next', (tester) async {
    await pumpApp(tester, const OnboardingView());

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Smart Recommendations'), findsOneWidget);
  });

  testWidgets('OnboardingView Skip button navigates to the login page', (tester) async {
    await pumpApp(tester, const OnboardingView());

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('TONGBA HOUSE'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
  });
}
