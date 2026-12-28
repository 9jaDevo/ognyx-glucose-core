import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ognyx_explorer/main.dart';
import 'package:ognyx_explorer/data.dart';

void main() {
  testWidgets('Changes coverage without changing the readings', (tester) async {
    await tester.pumpWidget(const Explorer());
    expect(find.text('60%'), findsOneWidget);
    expect(find.text('83.3%'), findsOneWidget);
    expect(find.text('48%'), findsOneWidget);
    for (final label in ['1 min', '2 min', '13 min', '5 min']) {
      final chip = find.widgetWithText(ChoiceChip, label);
      await tester.ensureVisible(chip);
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(find.text('60%'), findsOneWidget);
      expect(
        find.text(switch (label) {
          '1 min' => 'N/A',
          '2 min' => '0%',
          '13 min' => '40%',
          _ => '83.3%',
        }),
        findsOneWidget,
      );
      expect(
        find.text(switch (label) {
          '1 min' => '0%',
          '2 min' => '8%',
          '13 min' => '100%',
          _ => '48%',
        }),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Small phone, two views and accessible sliders', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const Explorer());
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Daily profile'));
    await tester.pumpAndSettle();
    expect(find.text('8.50'), findsOneWidget);
    expect(find.text('7.04'), findsOneWidget);
    expect(find.text('9.96'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.widget<Slider>(find.byType(Slider).first).onChanged!(0);
    tester.widget<Slider>(find.byType(Slider).last).onChanged!(1);
    await tester.pumpAndSettle();
    expect(find.text('1 of 14'), findsOneWidget);
    expect(
      find.text(profile(1)[0].percentiles!.p50.toStringAsFixed(2)),
      findsNWidgets(3),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Time in range'));
    await tester.pumpAndSettle();
    expect(find.text('48%'), findsOneWidget);
  });
}
