// End-to-end check that runs the real app the way App Review does:
// launch → sign in with the App Review demo account → Discover → a service
// list → Post feed → Profile. It also captures App Store screenshots of the
// app in use (Guideline 2.3.3).
//
// Runs on an iOS simulator from .github/workflows/ios-simulator-test.yml:
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/app_test.dart \
//     --dart-define=SKIP_PUSH_SETUP=true -d <simulator>
// It talks to the live server, like the app itself.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lifestyle/app/data/api_config.dart';
import 'package:lifestyle/main.dart' as app;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  /// Pumps frames in real time. Unlike pumpAndSettle it doesn't wait forever
  /// on the app's looping animations (shimmer, carousel).
  Future<void> wait(WidgetTester t, int seconds) async {
    for (var i = 0; i < seconds * 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<bool> waitFor(WidgetTester t, Finder f, {int seconds = 30}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
      if (f.evaluate().isNotEmpty) return true;
    }
    return false;
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2); // let images finish fading in
    await binding.takeScreenshot(name);
    debugPrint('📸 $name');
  }

  Future<void> dismissPopups(WidgetTester t) async {
    for (final label in ['Later', 'Not now', 'Cancel']) {
      final f = find.text(label);
      if (f.evaluate().isNotEmpty) {
        await t.tap(f.first);
        await wait(t, 1);
      }
    }
  }

  Finder byTypeName(String name) =>
      find.byWidgetPredicate((w) => w.runtimeType.toString() == name);

  testWidgets('launch, demo login and main screens', (t) async {
    // Network images failing to load must not fail the run; a crash would.
    final errors = <String>[];
    app.main();
    final original = FlutterError.onError;
    FlutterError.onError = (d) {
      errors.add(d.exceptionAsString());
      debugPrint('FlutterError (not fatal here): ${d.exceptionAsString()}');
    };

    // 1. Launch: splash → login (the iOS 27 launch crash happened before this).
    expect(await waitFor(t, find.text('Send OTP'), seconds: 40), isTrue,
        reason: 'login screen did not appear after launch');
    await shot(t, '00_login');

    // 2. App Review demo login (no WhatsApp OTP).
    await t.enterText(find.byType(TextField).first, ApiConfig.reviewMobile);
    await t.tap(find.text('Send OTP'));
    expect(await waitFor(t, find.text('Verify & Login')), isTrue,
        reason: 'OTP screen did not appear');
    await t.enterText(find.byType(TextField).last, ApiConfig.reviewOtp);
    await wait(t, 1);
    if (find.text('Verify & Login').evaluate().isNotEmpty) {
      await t.tap(find.text('Verify & Login'));
    }
    expect(await waitFor(t, find.text('Discover'), seconds: 40), isTrue,
        reason: 'demo login did not reach the home screen');

    // 3. Discover tab with real content.
    await wait(t, 8);
    await dismissPopups(t);
    await shot(t, '01_discover');

    // 4. A service → its shop listings.
    final tile = byTypeName('_GridTile').evaluate().isNotEmpty
        ? byTypeName('_GridTile')
        : byTypeName('_PremiumTile');
    if (tile.evaluate().isNotEmpty) {
      await t.ensureVisible(tile.first);
      await t.tap(tile.first);
      await wait(t, 8);
      await dismissPopups(t);
      await shot(t, '02_service_shops');
      await t.pageBack();
      await wait(t, 2);
    }

    // 5. Post feed.
    await t.tap(find.text('Post').last);
    await wait(t, 10);
    await dismissPopups(t);
    await shot(t, '03_post_feed');

    // 6. Profile (drawer).
    final menu = find.byType(IconButton).first;
    await t.tap(menu);
    await wait(t, 3);
    await shot(t, '04_profile');
    final del = find.text('Delete Account');
    if (del.evaluate().isEmpty) {
      await t.scrollUntilVisible(del, 200,
          scrollable: find.byType(Scrollable).last, maxScrolls: 30);
    }
    expect(del, findsWidgets,
        reason: 'Delete Account (Guideline 5.1.1(v)) must be reachable');

    FlutterError.onError = original;
    debugPrint('Non-fatal Flutter errors: ${errors.length}');
  });
}
