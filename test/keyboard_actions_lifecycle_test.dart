import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyboard_actions/keyboard_actions.dart';

KeyboardActionsConfig _config(FocusNode node) => KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      actions: [KeyboardActionsItem(focusNode: node)],
    );

Widget _app({
  required FocusNode node,
  required bool enable,
}) {
  return MaterialApp(
    home: Scaffold(
      body: KeyboardActions(
        enable: enable,
        config: _config(node),
        child: Center(child: TextField(focusNode: node)),
      ),
    ),
  );
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  testWidgets('pausing the app with KeyboardActions disabled does not throw',
      (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(_app(node: node, enable: false));

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    expect(tester.takeException(), isNull);
  }, variant: android);

  testWidgets('enabled bar shows on focus, Done dismisses it', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(_app(node: node, enable: true));

    expect(find.text('Done'), findsNothing);

    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(node.hasFocus, isTrue);
    expect(find.text('Done'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(node.hasFocus, isFalse);
    expect(find.text('Done'), findsNothing);
  }, variant: android);

  testWidgets('pausing the app while the enabled bar is open does not throw', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(_app(node: node, enable: true));
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  }, variant: android);
}
