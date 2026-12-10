import 'package:flutter_test/flutter_test.dart';
import 'package:liquor_shop/features/splash/presentation/pages/splash_view.dart';

import '../../../../support/test_helpers.dart';

void main() {
  testWidgets('SplashView renders the app title and tagline', (tester) async {
    await pumpApp(tester, const SplashView());

    expect(find.text('TONGBA HOUSE'), findsOneWidget);
    expect(find.text('ELEVATE YOUR SPIRITS'), findsOneWidget);

    // SplashView starts a 3s Timer that navigates onward; flush it so it
    // doesn't remain pending when the test tears down.
    await tester.pump(const Duration(seconds: 3));
  });
}
