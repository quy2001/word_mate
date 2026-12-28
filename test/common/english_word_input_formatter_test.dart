import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/common/utils.dart';

TextEditingValue _at(String text, [int? cursor]) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor ?? text.length),
    );

String _edit(String before, String after) => const EnglishWordInputFormatter()
    .formatEditUpdate(_at(before), _at(after))
    .text;

/// Mô phỏng bộ gõ Telex: gõ từng phím, gộp dấu như bộ gõ thật.
String _typeWithTelex(String keys) {
  const shapes = {'aa': 'â', 'ee': 'ê', 'oo': 'ô', 'dd': 'đ', 'aw': 'ă', 'ow': 'ơ', 'uw': 'ư'};
  const tones = {'s': 'áéíóúý', 'f': 'àèìòùỳ', 'r': 'ảẻỉỏủỷ', 'x': 'ãẽĩõũỹ', 'j': 'ạẹịọụỵ'};
  var value = _at('');
  for (final key in keys.split('')) {
    final text = value.text;
    var next = text + key;
    final pair = text.isEmpty ? '' : text[text.length - 1] + key;
    final vowel = text.lastIndexOf(RegExp('[aeiouy]'));
    if (shapes.containsKey(pair)) {
      next = text.substring(0, text.length - 1) + shapes[pair]!;
    } else if (key == 'w') {
      next = '$textư';
    } else if (tones.containsKey(key) && vowel >= 0 && text.length - vowel <= 3) {
      final accented = tones[key]!['aeiouy'.indexOf(text[vowel])];
      next = text.replaceRange(vowel, vowel + 1, accented);
    }
    value = const EnglishWordInputFormatter().formatEditUpdate(value, _at(next));
  }
  return value.text;
}

void main() {
  test('gõ từ tiếng Anh bằng Telex không mất chữ', () {
    for (final word in [
      'book', 'see', 'test', 'tens', 'add', 'work', 'how', 'law', 'new',
      'window', 'successful', 'jazz', 'express', 'coffee', 'aardvark', 'error',
    ]) {
      expect(_typeWithTelex(word), word);
    }
  });

  test('bỏ dấu tự do: phím dấu gõ sau phụ âm vẫn nằm đúng chỗ', () {
    expect(_edit('dat', 'dât'), 'data');
    expect(_edit('da', 'đa'), 'dad');
  });

  test('bộ gõ xoá rồi chèn lại (iOS) vẫn đúng', () {
    expect(_edit('t', 'tén'), 'tens');
    expect(_edit('b', 'bô'), 'boo');
  });

  test('gõ ở giữa từ giữ đúng vị trí con trỏ', () {
    final result = const EnglishWordInputFormatter()
        .formatEditUpdate(_at('text', 2), _at('téxt', 2));
    expect(result.text, 'tesxt');
    expect(result.selection.end, 3);
  });

  test('dán từ có dấu thì chỉ bỏ dấu', () {
    expect(_edit('', 'café'), 'cafe');
    expect(_edit('', 'résumé'), 'resume');
  });

  test('giữ dấu nháy cong và gạch ngang dạng ASCII', () {
    expect(_edit('don', 'don\u2019'), "don'");
    expect(_edit('', 'don\u2019t'), "don't");
    expect(_edit('', 'well\u2013known'), 'well-known');
  });

  test('văn bản ASCII được giữ nguyên, ký tự lạ bị loại', () {
    expect(_edit('', 'look up'), 'look up');
    expect(_edit('hi', 'hi😀'), 'hi');
  });
}
