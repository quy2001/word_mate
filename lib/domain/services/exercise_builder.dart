import 'dart:math';

import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/services/word_forms.dart';

enum ExerciseKind {
  /// Giới thiệu từ chưa học lần nào, không phải câu hỏi.
  introduce,
  meaningChoice,
  wordChoice,

  /// Chọn từ điền vào chỗ trống trong câu.
  cloze,

  /// Nghe rồi viết lại từ.
  listen,

  /// Nhìn nghĩa rồi viết từ.
  typeWord,

  /// Xếp các chữ thành câu.
  arrange;

  bool get isTyped => this == listen || this == typeWord;

  /// Xếp câu chủ yếu là ngữ pháp, sai không có nghĩa là quên từ.
  bool get testsMemory => this != introduce && this != arrange;
}

class Exercise {
  final ExerciseKind kind;
  final StudyWord word;
  final String answer;

  /// Các lựa chọn, hoặc các chữ cần xếp.
  final List<String> options;
  final ExampleSentence? sentence;

  const Exercise({
    required this.kind,
    required this.word,
    this.answer = '',
    this.options = const [],
    this.sentence,
  });
}

/// Soạn một phiên bài tập từ các từ của người dùng.
class ExerciseBuilder {
  static const maxWords = 8;
  static const _choices = 4, _introAtOnce = 3, _maxArrange = 2;
  static const _maxTypedLength = 24;

  final Random _random;

  ExerciseBuilder([Random? random]) : _random = random ?? Random();

  /// [pool] là mọi từ của người dùng, để lấy lựa chọn sai. [examples] là câu mẫu
  /// theo id của từ, câu hợp nghĩa nhất đứng trước.
  List<Exercise> build({
    required List<StudyWord> words,
    required List<StudyWord> pool,
    Map<int, List<ExampleSentence>> examples = const {},
  }) {
    // Ít từ thì hỏi mỗi từ nhiều kiểu hơn
    final rounds = words.length <= 3 ? 3 : (words.length <= 6 ? 2 : 1);
    final used = <ExerciseKind, int>{};
    final asked = {for (final w in words) w.id: <ExerciseKind>{}};

    Exercise ask(StudyWord word, int round) {
      final possible = {
        ExerciseKind.meaningChoice,
        ExerciseKind.wordChoice,
        if (_clozeSentence(word, examples) != null) ExerciseKind.cloze,
        if (word.word.length <= _maxTypedLength) ...[ExerciseKind.listen, ExerciseKind.typeWord],
      };
      final fresh = possible.difference(asked[word.id]!);
      // Từ còn mới thì nhận mặt trước, các lượt sau mới phải tự nhớ ra
      final easy = word.streak == 0 && round == 0;
      final suited = fresh.where((k) => easy ? !k.isTyped : k != ExerciseKind.meaningChoice).toList();
      final candidates = (suited.isEmpty ? (fresh.isEmpty ? possible : fresh).toList() : suited)..shuffle(_random);
      candidates.sort((a, b) => (used[a] ?? 0).compareTo(used[b] ?? 0));
      final kind = candidates.first;
      used[kind] = (used[kind] ?? 0) + 1;
      asked[word.id]!.add(kind);
      return create(kind, word, pool: pool, examples: examples);
    }

    final session = <Exercise>[];
    for (var i = 0; i < words.length; i += _introAtOnce) {
      final group = words.sublist(i, min(i + _introAtOnce, words.length));
      session
        ..addAll([for (final w in group) if (w.isNew) create(ExerciseKind.introduce, w, pool: pool, examples: examples)])
        ..addAll([for (final w in group) ask(w, 0)]);
    }
    for (var round = 1; round < rounds; round++) {
      session.addAll([for (final w in [...words]..shuffle(_random)) ask(w, round)]);
    }
    session.addAll([
      for (final w in words)
        if (_arrangeSentence(w, examples) != null)
          create(ExerciseKind.arrange, w, pool: pool, examples: examples),
    ].take(_maxArrange));
    return session;
  }

  Exercise create(
    ExerciseKind kind,
    StudyWord word, {
    required List<StudyWord> pool,
    Map<int, List<ExampleSentence>> examples = const {},
  }) {
    switch (kind) {
      case ExerciseKind.meaningChoice:
        return Exercise(
          kind: kind,
          word: word,
          answer: word.meaning,
          options: _options(word.meaning, [for (final w in _others(word, pool)) w.meaning]),
        );
      case ExerciseKind.wordChoice:
        return Exercise(
          kind: kind,
          word: word,
          answer: word.word,
          options: _options(word.word, [for (final w in _others(word, pool)) w.word]),
        );
      case ExerciseKind.cloze:
        final sentence = _clozeSentence(word, examples)!;
        // Đầu câu viết hoa thì lựa chọn vẫn viết thường như nhau
        return Exercise(
          kind: kind,
          word: word,
          answer: word.word,
          sentence: sentence,
          options: _options(word.word, [for (final w in _others(word, pool)) w.word]),
        );
      case ExerciseKind.arrange:
        final sentence = _arrangeSentence(word, examples)!;
        return Exercise(
          kind: kind,
          word: word,
          answer: sentence.text,
          sentence: sentence,
          options: _shuffled(sentence.text.split(' ')),
        );
      case ExerciseKind.introduce:
        // Câu ví dụ của từ, kèm bản dịch nếu kho câu có
        final own = word.example.split('\n');
        final known = [for (final s in examples[word.id] ?? const <ExampleSentence>[]) if (own.contains(s.text)) s];
        return Exercise(kind: kind, word: word, answer: word.word, sentence: known.isEmpty ? null : known.first);
      case ExerciseKind.listen || ExerciseKind.typeWord:
        return Exercise(kind: kind, word: word, answer: word.word);
    }
  }

  /// Hỏi lại: đảo chỗ các lựa chọn để không trả lời theo vị trí.
  Exercise reshuffle(Exercise e) => Exercise(
        kind: e.kind,
        word: e.word,
        answer: e.answer,
        sentence: e.sentence,
        options: _shuffled(e.options),
      );

  List<String> _shuffled(List<String> items) {
    final result = [...items];
    for (var i = 0; i < 5; i++) {
      result.shuffle(_random);
      if (result.join(' ') != items.join(' ')) break;
    }
    return result;
  }

  List<String> _options(String answer, Iterable<String> others) {
    final seen = {answer.toLowerCase()};
    final wrong = <String>[];
    for (final other in others) {
      if (wrong.length == _choices - 1) break;
      if (seen.add(other.toLowerCase())) wrong.add(other);
    }
    return [answer, ...wrong]..shuffle(_random);
  }

  /// Từ khác dùng làm lựa chọn sai: cùng loại từ trước, không lấy từ đồng nghĩa.
  List<StudyWord> _others(StudyWord word, List<StudyWord> pool) {
    final spare = [
      for (final (i, (w, m, t)) in _spareWords.indexed) StudyWord(id: -1 - i, word: w, meaning: m, type: t),
    ];
    bool isDifferent(StudyWord w) =>
        WordForms.normalize(w.word) != WordForms.normalize(word.word) &&
        meaningParts(w.meaning).intersection(meaningParts(word.meaning)).isEmpty;
    bool isSameType(StudyWord w) => word.type.isNotEmpty && w.type == word.type;
    final own = pool.where(isDifferent).toList()..shuffle(_random);
    final extra = spare.where(isDifferent).toList()..shuffle(_random);
    return [
      ...own.where(isSameType),
      if (word.type.isNotEmpty) ...extra.where(isSameType),
      ...own.where((w) => !isSameType(w)),
      ...extra.where((w) => !isSameType(w)),
    ];
  }

  /// "đạt được, giành được" -> {đạt được, giành được}
  static Set<String> meaningParts(String meaning) => {
        for (final part in meaning.toLowerCase().replaceAll(RegExp(r'\([^)]*\)'), ' ').split(RegExp(r'[,;/]')))
          if (part.trim().length > 1) part.trim(),
      };

  static ExampleSentence? _clozeSentence(StudyWord word, Map<int, List<ExampleSentence>> examples) {
    final base = WordForms.normalize(word.word);
    for (final s in examples[word.id] ?? const <ExampleSentence>[]) {
      // Từ đã biến đổi ("achieved") thì lộ đáp án giữa các từ nguyên dạng
      if (s.usedForm.toLowerCase() == base && s.text.split(' ').length >= base.split(' ').length + 2) return s;
    }
    return null;
  }

  static ExampleSentence? _arrangeSentence(StudyWord word, Map<int, List<ExampleSentence>> examples) {
    for (final s in examples[word.id] ?? const <ExampleSentence>[]) {
      // Không có bản dịch thì không biết phải xếp thành câu nào
      if (s.translation.isEmpty) continue;
      final count = s.text.split(' ').length;
      if (count >= 4 && count <= 8) return s;
    }
    return null;
  }

  /// Lấp chỗ khi người dùng còn ít từ.
  static const _spareWords = [
    ('window', 'cửa sổ', 'noun'), ('river', 'dòng sông', 'noun'), ('kitchen', 'nhà bếp', 'noun'), //
    ('teacher', 'giáo viên', 'noun'), ('ticket', 'vé', 'noun'), ('shoulder', 'vai', 'noun'),
    ('borrow', 'mượn', 'verb'), ('climb', 'leo trèo', 'verb'), ('forget', 'quên', 'verb'),
    ('laugh', 'cười', 'verb'), ('repair', 'sửa chữa', 'verb'), ('choose', 'lựa chọn', 'verb'),
    ('empty', 'trống rỗng', 'adj'), ('heavy', 'nặng', 'adj'), ('quiet', 'yên tĩnh', 'adj'),
    ('famous', 'nổi tiếng', 'adj'), ('cheap', 'rẻ', 'adj'), ('hungry', 'đói', 'adj'),
    ('slowly', 'chậm rãi', 'adv'), ('often', 'thường xuyên', 'adv'), ('together', 'cùng nhau', 'adv'),
    ('almost', 'gần như', 'adv'), ('outside', 'bên ngoài', 'adv'), ('suddenly', 'đột nhiên', 'adv'),
  ];
}
