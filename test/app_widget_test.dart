import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flip7_card_counter/main.dart';

void main() {
  testWidgets('setup starts a table and a number tap updates the hand', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const FlipSevenApp());
    await tester.pumpAndSettle();

    expect(find.text('Flip7 Card Counter'), findsOneWidget);
    await tester.ensureVisible(find.text('Start round'));
    await tester.tap(find.text('Start round'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Classic'), findsWidgets);
    expect(find.text('Stay'), findsOneWidget);

    final twelve = find.text('12');
    expect(twelve, findsWidgets);
    await tester.tap(twelve.first);
    await tester.pumpAndSettle();

    expect(find.textContaining('12/12'), findsNothing);
    expect(find.textContaining('11/12'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pumpAndSettle();
    expect(find.text('Advice'), findsOneWidget);
    expect(find.text('Next card'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsWidgets);
  });
}
