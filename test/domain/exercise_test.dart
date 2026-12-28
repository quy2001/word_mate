import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/services/answer_check.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/domain/services/sentence_check.dart';
import 'package:word_mate/domain/services/word_forms.dart';

void main() {
  test('nhận ra từ trong câu dù đã biến đổi', () {
    for (final (word, sentence, form) in const [
      ('achieve', 'She achieved her goal.', 'achieved'),
      ('stop', 'It is stopping now.', 'stopping'),
      ('study', 'He studies hard.', 'studies'),
      ('go', 'We went home.', 'went'),
      ('to go', 'They go home.', 'go'),
      ('child', 'Two Children play.', 'Children'),
      ('look after', 'He looked after them.', 'looked after'),
      ('bus stop', 'Three bus stops.', 'bus stops'),
      ('well-known', 'A well-known man.', 'well-known'),
      ('die', 'It is dying.', 'dying'),
      ('box', 'Two boxes.', 'boxes'),
      ('cat', "The cat's tail.", 'cat'),
    ]) {
      final at = WordForms(word).find(sentence);
      expect(at == null ? null : sentence.substring(at.start, at.end), form, reason: word);
    }
    for (final (word, sentence) in const [
      ('art', 'I start now.'), ('go', 'A good dog.'), ('go', ''), ('', 'Any text'), ('known', 'A well-known man'), //
    ]) {
      expect(WordForms(word).find(sentence), isNull, reason: '$word / $sentence');
    }
    expect(WordForms('c++ (x)').find('I use c++ (x) daily'), isNotNull); // ký tự đặc biệt không làm hỏng
  });

  test('chấm câu gõ tay: bỏ qua hoa thường, tha một lỗi gõ ở từ dài', () {
    expect(AnswerCheck.check('  Achieve. ', 'achieve'), AnswerResult.correct);
    expect(AnswerCheck.check('go', 'to go'), AnswerResult.correct);
    expect(AnswerCheck.check('well known', 'well-known'), AnswerResult.correct);
    for (final close in ['acheive', 'achive', 'achievee', 'achiewe', 'achiev']) {
      expect(AnswerCheck.check(close, 'achieve'), AnswerResult.close, reason: close);
    }
    for (final (given, expected) in const [('cut', 'cat'), ('', 'achieve'), ('acheve it', 'achieve'), ('window', 'achieve')]) {
      expect(AnswerCheck.check(given, expected), AnswerResult.wrong, reason: given);
    }
  });

  test('soát câu người học viết', () {
    final word = WordForms('decision');
    final good = SentenceCheck.of('It was a hard decision.', word);
    expect((good.usesWord, good.isLongEnough, good.isTidy, good.canSave), (true, true, true, true));
    final rough = SentenceCheck.of('we made two decisions', word);
    expect((rough.isTidy, rough.canSave), (false, true));
    expect(SentenceCheck.of('Decision.', word).canSave, isFalse);
    expect(SentenceCheck.wordsToSpell("Yesterday I met Lan and don't knw"), {'Yesterday', 'met', 'and', "don't", 'knw'});
  });

  group('soạn bài', () {
    StudyWord word(int id, {String? text, String? meaning, bool isNew = false, int streak = 0, String type = 'noun'}) =>
        StudyWord(
            id: id, word: text ?? 'word$id', meaning: meaning ?? 'nghĩa $id', type: type, isNew: isNew, streak: streak);

    test('mỗi câu đủ 4 lựa chọn khác nhau, có đáp án, không có từ đồng nghĩa', () {
      for (var seed = 0; seed < 60; seed++) {
        final words = [
          word(1, text: 'big', meaning: 'to, lớn', type: 'adj', isNew: true),
          word(2, text: 'large', meaning: 'lớn; rộng', type: 'adj'),
          word(3, text: 'record', meaning: 'ghi lại', type: 'verb'),
          word(4, text: 'record', meaning: 'kỷ lục'),
        ].take(1 + seed % 4).toList();
        final session = ExerciseBuilder(Random(seed)).build(words: words, pool: words);
        expect({for (final e in session) e.word.id}, {for (final w in words) w.id});
        expect(session.first.kind, ExerciseKind.introduce);
        for (final e in session.where((e) => e.options.isNotEmpty)) {
          expect(e.options.toSet(), hasLength(4), reason: '$seed');
          expect(e.options, contains(e.answer));
          if (e.word.id == 1) expect(e.options, isNot(contains(anyOf('large', 'lớn; rộng'))));
          if (e.word.id == 3) expect(e.options, isNot(contains('kỷ lục')));
        }
        // Không hỏi một từ hai lần cùng một kiểu
        final asked = [for (final e in session) '${e.word.id}${e.kind}'];
        expect(asked.toSet(), hasLength(asked.length));
      }
    });

    test('từ biến đổi trong câu thì không làm bài điền từ, không có bản dịch thì không xếp câu', () {
      const changed = ExampleSentence(text: 'She achieved her goal today.', start: 4, end: 12);
      const plain = ExampleSentence(text: 'I will achieve it.', start: 7, end: 14);
      Set<ExerciseKind> kinds(ExampleSentence s) => {
            for (var seed = 0; seed < 30; seed++)
              for (final e in ExerciseBuilder(Random(seed)).build(
                words: [word(1, text: 'achieve', type: 'verb', streak: 2)],
                pool: const [],
                examples: {1: [s]},
              )) e.kind,
          };
      expect(kinds(changed), isNot(contains(ExerciseKind.cloze)));
      expect(kinds(plain), contains(ExerciseKind.cloze));
      expect(kinds(plain), isNot(contains(ExerciseKind.arrange)));
    });
  });
}
