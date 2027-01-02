import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/presentation/motion/letter_rise.dart';

void main() {
  testWidgets('chữ trồi lên: trình đọc màn hình đọc trọn chữ, xong thì là chữ thường', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Center(child: LetterRise('cửa sổ', style: TextStyle(fontSize: 30)))));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.bySemanticsLabel('cửa sổ'), findsOneWidget);
    final size = tester.getSize(find.byType(LetterRise));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(LetterRise)), size);
    expect(find.ancestor(of: find.text('cửa sổ'), matching: find.byType(Opacity)), findsNothing);
    semantics.dispose();
  });
}
