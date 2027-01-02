import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/domain/services/word_details.dart';
import 'package:word_mate/domain/services/word_forms.dart';

/// Từ điển gắn sẵn trong app, tra không cần mạng. Dữ liệu do các file
/// `tool/build_*.py` dựng.
class LocalDictionary implements DictionaryRepository {
  static const meaningsAsset = 'assets/data/en_vi.tsv';
  static const detailsAsset = 'assets/data/en_details.tsv';
  static const sentencesAsset = 'assets/data/sentences.tsv';
  static const packsAsset = 'assets/data/word_packs.tsv';

  final Map<String, Future<_SortedLines>> _files = {};

  Future<_SortedLines> _open(String asset) async {
    try {
      return await (_files[asset] ??= _SortedLines.load(asset));
    } catch (_) {
      _files.remove(asset); // cho phép thử lại ở lần sau
      rethrow;
    }
  }

  Future<List<(String, String)>>? _sentences;

  /// Câu mẫu và bản dịch: câu của các bộ từ có sẵn, rồi tới kho câu chung, câu
  /// ngắn đứng trước.
  Future<List<(String, String)>> _loadSentences() async {
    try {
      return await (_sentences ??= _readSentences());
    } catch (_) {
      _sentences = null; // cho phép thử lại ở lần sau
      rethrow;
    }
  }

  static Future<List<(String, String)>> _readSentences() async => [
        for (final pack in await readPacks())
          for (final w in pack.words) (w.sentence, w.translation),
        for (final line in const LineSplitter().convert(await _readText(sentencesAsset)))
          if (line.split('\t') case [final english, final vietnamese]) (english, vietnamese),
      ];

  static Future<List<WordPack>> readPacks() async => WordPack.parse(await _readText(packsAsset));

  /// Không dùng `loadString` vì hàm đó giữ nguyên cả file trong bộ nhớ.
  static Future<String> _readText(String asset) async {
    final data = await rootBundle.load(asset);
    return utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }

  @override
  Future<List<ExampleSentence>> examples(String word, {String meaning = '', int limit = 3}) async {
    final forms = WordForms(word);
    if (forms.base.isEmpty) return const [];
    final parts = ExerciseBuilder.meaningParts(meaning).map(RegExp.escape).join('|');
    final sameSense =
        parts.isEmpty ? null : RegExp('(?<!\\p{L})(?:$parts)(?!\\p{L})', caseSensitive: false, unicode: true);
    final found = <(int, ExampleSentence)>[];
    for (final (text, translation) in await _loadSentences()) {
      final at = forms.find(text);
      if (at == null) continue;
      final length = text.split(' ').length;
      final score = (sameSense?.hasMatch(translation) ?? false ? 4 : 0) +
          (length >= 5 && length <= 10 ? 2 : 0) +
          (text.substring(at.start, at.end).toLowerCase() == forms.base ? 1 : 0);
      found.add((
        found.length - score * 100000,
        ExampleSentence(text: text, translation: translation, start: at.start, end: at.end),
      ));
    }
    found.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final (_, sentence) in found.take(limit)) sentence];
  }

  static String _normalize(String word) => word.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  @override
  Future<List<MeaningSuggestion>> suggestMeanings(String word) async {
    final key = _normalize(word);
    if (key.isEmpty) return const [];
    final meanings = await _open(meaningsAsset);
    for (final candidate in _candidates(key)) {
      var line = meanings.find(candidate);
      // Dạng biến đổi (went, children) trỏ về từ gốc
      if (line != null && line.startsWith('=')) line = meanings.find(line.substring(1));
      if (line != null && !line.startsWith('=')) return _parseMeanings(line);
    }
    return const [];
  }

  @override
  Future<WordDetails?> lookUp(String word) async {
    final key = _normalize(word);
    if (key.isEmpty) return null;
    final (details, meanings) = await (_open(detailsAsset), _open(meaningsAsset)).wait;

    final ipa = _ipaOf(details, key);
    var senses = const <WordSense>[];
    var isKnown = ipa.isNotEmpty && !key.contains(' ');
    for (final candidate in _candidates(key)) {
      final redirect = meanings.find(candidate);
      isKnown = isKnown || redirect != null;
      for (final base in [candidate, if (redirect != null && redirect.startsWith('=')) redirect.substring(1)]) {
        if (senses.isEmpty) senses = _parseSenses(details.find(base));
      }
      if (senses.isNotEmpty) break;
    }
    return isKnown || senses.isNotEmpty ? WordDetails(ipa: ipa, senses: senses) : null;
  }

  /// Cụm từ không có phiên âm riêng thì ghép phiên âm của từng chữ.
  static String _ipaOf(_SortedLines details, String key) {
    String direct(String word) => details.find(word)?.split('\t').first ?? '';
    final whole = direct(key);
    if (whole.isNotEmpty) return whole;
    final words = key.split(RegExp('[ -]+')).where((w) => w.isNotEmpty).toList();
    if (words.length < 2) return '';
    final parts = [for (final w in words) direct(w)];
    if (parts.any((p) => p.isEmpty)) return '';
    return '/${parts.map((p) => p.replaceAll('/', '')).join(' ')}/';
  }

  static List<WordSense> _parseSenses(String? line) => [
        for (final cell in (line ?? '').split('\t').skip(1))
          if ((cell.indexOf(':'), cell.lastIndexOf('|')) case (final i, final j) when i > 0 && j > i)
            WordSense(
              type: cell.substring(0, i),
              definition: cell.substring(i + 1, j),
              example: cell.substring(j + 1),
            ),
      ];

  /// Từ đang nhập, rồi tới các dạng gốc có thể có của nó.
  static Iterable<String> _candidates(String key) sync* {
    yield key;
    if (key.startsWith('to ')) yield key.substring(3);
    String cut(int n) => key.substring(0, key.length - n);
    if (key.length < 4) return;
    if (key.endsWith('ies') || key.endsWith('ied')) yield '${cut(3)}y';
    if (key.endsWith('s')) yield cut(1);
    if (key.endsWith('es')) yield cut(2);
    for (final suffix in const ['ed', 'ing']) {
      if (!key.endsWith(suffix) || key.length < suffix.length + 3) continue;
      final stem = cut(suffix.length);
      yield stem;
      yield '${stem}e';
      if (stem[stem.length - 1] == stem[stem.length - 2]) yield stem.substring(0, stem.length - 1);
    }
  }

  /// Lấy xen kẽ các loại từ, để nghĩa chính của mỗi loại đều đứng gần đầu.
  static List<MeaningSuggestion> _parseMeanings(String line) {
    final groups = [
      for (final group in line.split('\t'))
        if (group.indexOf(':') case final i when i > 0) (group.substring(0, i), group.substring(i + 1).split('|')),
    ];
    final longest = groups.fold(0, (n, g) => max(n, g.$2.length));
    return [
      for (var i = 0; i < longest; i++)
        for (final (type, meanings) in groups)
          if (i < meanings.length) MeaningSuggestion(meanings[i], type),
    ];
  }
}

/// File chữ có các dòng xếp theo thứ tự byte của từ đứng đầu: tìm nhị phân thẳng
/// trên dữ liệu thô, không phải đọc hết thành chuỗi.
class _SortedLines {
  static const _tab = 0x09, _newline = 0x0A;

  final Uint8List data;

  const _SortedLines(this.data);

  static Future<_SortedLines> load(String asset) async {
    final data = await rootBundle.load(asset);
    return _SortedLines(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }

  /// Phần sau từ [key] trên dòng của nó, hoặc null nếu không có.
  String? find(String key) {
    final target = utf8.encode(key);
    var low = 0, high = data.length;
    while (low < high) {
      var start = (low + high) >> 1;
      while (start > low && data[start - 1] != _newline) {
        start--;
      }
      var end = data.indexOf(_newline, start);
      if (end < 0) end = data.length;
      final order = _compare(start, target);
      if (order == 0) return utf8.decode(Uint8List.sublistView(data, start + target.length + 1, end));
      if (order < 0) {
        low = end + 1;
      } else {
        high = start;
      }
    }
    return null;
  }

  int _compare(int start, List<int> target) {
    for (var i = 0; i < target.length; i++) {
      final byte = start + i < data.length ? data[start + i] : _tab;
      if (byte == _tab) return -1;
      if (byte != target[i]) return byte - target[i];
    }
    return data[start + target.length] == _tab ? 0 : 1;
  }
}
