import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/data/data_sources/local/local_dictionary.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dictionary = LocalDictionary();
  Future<List<String>> texts(String word) async => [for (final m in await dictionary.suggestMeanings(word)) m.text];

  test('nghĩa thông dụng đứng đầu', () async {
    for (final (word, meaning) in const [
      ('curious', 'tò mò'), ('fast', 'nhanh'), ('bank', 'ngân hàng'), ('eat', 'ăn'), ('achieve', 'đạt được'), //
      ('beautiful', 'đẹp'), ('environment', 'môi trường'), ('look after', 'trông nom'),
    ]) {
      expect((await texts(word)).first, startsWith(meaning), reason: word);
    }
  });

  test('viết hoa, thừa khoảng trắng và dạng biến đổi vẫn ra từ gốc', () async {
    expect(await texts('  Look   AFTER '), await texts('look after'));
    expect(await texts('went'), await texts('go'));
    expect(await texts('children'), await texts('child'));
    expect(await texts('to achieve'), await texts('achieve'));
    expect(await texts('smartphones'), await texts('smartphone'));
  });

  test('từ không có, chữ lạ thì trả về rỗng', () async {
    for (final word in ['', ' ', 'zzzzqq', 'aaaaaaaaa', '~~~', 'sẽ', '=go', 'cur\tious']) {
      expect(await texts(word), isEmpty, reason: word);
    }
  });

  test('mọi dòng đúng thứ tự và tìm thấy được', () async {
    final lines = const LineSplitter().convert(File(LocalDictionary.meaningsAsset).readAsStringSync());
    expect(lines.length, greaterThan(100000));
    String wordOf(String line) => line.substring(0, line.indexOf('\t'));
    for (var i = 1; i < lines.length; i++) {
      expect(wordOf(lines[i - 1]).compareTo(wordOf(lines[i])), lessThan(0));
    }
    for (var i = 0; i < lines.length; i += 7) {
      expect(await dictionary.suggestMeanings(wordOf(lines[i])), isNotEmpty, reason: lines[i]);
    }
    expect(await dictionary.suggestMeanings(wordOf(lines.last)), isNotEmpty);
  });

  test('phiên âm, định nghĩa, ví dụ của từ thông dụng', () async {
    final fast = (await dictionary.lookUp('Fast'))!;
    expect(fast.ipa, '/fæst/');
    expect(fast.senses.map((s) => s.type), containsAll(['noun', 'verb', 'adj', 'adv']));
    expect(fast.exampleFor('verb'), contains('fast'));
    expect(fast.exampleFor('adverb'), fast.exampleFor('adv'));
    expect(fast.exampleFor('other'), isEmpty);
    expect(fast.exampleFor(null), isNotEmpty);
    expect((await dictionary.lookUp('environment'))!.ipa, '/ɪnˈvaɪrənmənt/');
  });

  test('cụm từ ghép phiên âm, dạng biến đổi lấy định nghĩa của từ gốc', () async {
    expect((await dictionary.lookUp('look after'))!.ipa, '/lʊk ˈæftər/');
    final went = (await dictionary.lookUp('went'))!;
    expect(went.ipa, '/went/');
    expect(went.senses.first.definition, (await dictionary.lookUp('go'))!.senses.first.definition);
  });

  test('từ không có thì trả về null', () async {
    for (final word in ['', 'zzzzqq', 'xin chào', 'zzz qqq']) {
      expect(await dictionary.lookUp(word), isNull, reason: word);
    }
  });

  test('mọi dòng chi tiết đúng định dạng và tìm thấy được', () async {
    final lines = const LineSplitter().convert(File(LocalDictionary.detailsAsset).readAsStringSync());
    expect(lines.length, greaterThan(80000));
    for (var i = 0; i < lines.length; i++) {
      final cells = lines[i].split('\t');
      if (i > 0) expect(lines[i - 1].split('\t').first.compareTo(cells.first), lessThan(0));
      expect(cells[1], anyOf(isEmpty, matches(RegExp(r'^/[^/]+/$'))), reason: lines[i]);
      if (i % 11 != 0) continue;
      final details = await dictionary.lookUp(cells.first);
      expect(details!.senses.length, greaterThanOrEqualTo(cells.length - 2), reason: lines[i]);
      expect(details.senses.every((s) => s.definition.isNotEmpty), isTrue, reason: lines[i]);
    }
  });

  test('câu mẫu: có dùng từ, có bản dịch, câu đúng nghĩa đứng trước', () async {
    for (final (word, meaning) in const [('bank', 'ngân hàng'), ('decision', 'quyết định'), ('travel', 'du lịch'), ('go', 'đi')]) {
      final found = await dictionary.examples(word, meaning: meaning);
      expect(found, hasLength(3), reason: word);
      expect(found.first.translation.toLowerCase(), contains(meaning), reason: word);
      for (final s in found) {
        expect(s.usedForm, isNotEmpty);
      }
    }
    expect(await dictionary.examples('zzzzqq'), isEmpty);
    expect(await dictionary.examples('  '), isEmpty);
    final watch = Stopwatch()..start();
    for (final word in ['window', 'teacher', 'improve', 'famous', 'look after', 'quiet', 'learn', 'happy']) {
      await dictionary.examples(word, meaning: 'nghĩa', limit: 12);
    }
    // ignore: avoid_print
    print('8 từ: ${watch.elapsedMilliseconds} ms');
  });
}
