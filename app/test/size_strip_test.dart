import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hello_monday/core/widgets/size_strip.dart';

void main() {
  testWidgets('size strip reports the tapped size', (tester) async {
    final tapped = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizeStrip(
            sizes: const ['S', 'M'],
            selected: const {'M'},
            onTap: tapped.add,
          ),
        ),
      ),
    );

    await tester.tap(find.text('S'));
    expect(tapped, ['S']);

    final node = tester.getSemantics(find.bySemanticsLabel('Ukuran M'));
    expect(node.label, 'Ukuran M');
    expect(
      node.getSemanticsData().flagsCollection.isSelected,
      Tristate.isTrue,
    );
  });
}
