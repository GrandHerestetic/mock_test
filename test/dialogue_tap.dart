import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hit the actual glyphs, including when the line wraps on a small screen.
Future<void> tapWord(WidgetTester tester, String line, String word) async {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(line));
  final start = line.lastIndexOf(word);
  expect(start, greaterThanOrEqualTo(0));
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start, extentOffset: start + word.length),
  );
  await tester.tapAt(paragraph.localToGlobal(boxes.first.toRect().center));
  await tester.pumpAndSettle();
}
