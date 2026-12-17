import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:singklix/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  void ignoreNetworkImageErrors() {
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      if (details.exception is NetworkImageLoadException) {
        return;
      }
      originalOnError?.call(details);
    };
  }

  testWidgets('Singklix mobile smoke test', (WidgetTester tester) async {
    ignoreNetworkImageErrors();
    await tester.pumpWidget(const SingklixApp());
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Singklix desktop platform layout test', (WidgetTester tester) async {
    ignoreNetworkImageErrors();
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const SingklixApp());
    // Wait for TMDB HTTP timeout/fallback cleanly
    await tester.pump(const Duration(seconds: 7));

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Favorite'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Continue watching'), findsOneWidget);
    expect(find.text('Movies'), findsOneWidget);
    expect(find.text('TV Series'), findsOneWidget);
    expect(find.text('You Might Like'), findsOneWidget);

    // Navigate to Favorite & Settings from sidebar
    await tester.tap(find.text('Favorite'));
    await tester.pumpAndSettle();
    expect(find.text('My Favorites'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Platform Settings'), findsOneWidget);
  });
}
