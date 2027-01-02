import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/data/data_sources/local/local_dictionary.dart';
import 'package:word_mate/data/repositories/word_pack_repository_impl.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/domain/services/word_forms.dart';

import '../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dictionary = LocalDictionary();
  late TestDatabase db;
  late WordPackRepositoryImpl packs;
  useTestDatabase((d) {
    db = d;
    packs = WordPackRepositoryImpl(d.cards, dictionary);
  });

  test('bốn bộ, mỗi bộ 50 từ, không trùng, đủ phiên âm và câu dùng đúng từ', () async {
    final all = await packs.getPacks();
    expect([for (final p in all) p.id], WordPackId.values);
    final keys = <String>{};
    for (final pack in all) {
      expect(pack.words, hasLength(50), reason: pack.id.name);
      for (final w in pack.words) {
        expect(keys.add(w.key), isTrue, reason: 'trùng ${w.word}');
        expect(const ['noun', 'verb', 'adj', 'adv', 'other'], contains(w.type), reason: w.word);
        final at = WordForms(w.word).find(w.sentence);
        expect(at, isNotNull, reason: w.sentence);
        expect(w.meaning, isNotEmpty);
        expect(w.translation, matches(RegExp(r'[.?!]$')), reason: w.word);
      }
      await packs.addWords(pack.id, pack.words);
    }
    for (final card in await db.cards.getCards()) {
      expect(card['ipa'], matches(RegExp(r'^/.+/$')), reason: 'phiên âm ${card['word']}');
    }
  });

  test('từ nào cũng có bài điền từ hoặc xếp câu từ kho câu song ngữ', () async {
    for (final pack in await packs.getPacks()) {
      for (final w in pack.words) {
        final examples = await dictionary.examples(w.word, meaning: w.meaning, limit: 12);
        expect(examples.map((e) => e.text), contains(w.sentence), reason: w.word);
        final word = StudyWord(id: 1, word: w.word, meaning: w.meaning, type: w.type);
        expect(
          () => ExerciseBuilder().create(ExerciseKind.cloze, word, pool: const [], examples: {1: examples}),
          returnsNormally,
          reason: w.word,
        );
      }
    }
  });

  test('thêm vào đúng chủ đề, bỏ qua từ đã lưu, thêm lại không trùng', () async {
    await db.cards.addCard(word: 'Passport', meaning: 'của tôi');
    final travel = (await packs.getPacks())[WordPackId.travel.index];
    expect(await packs.addWords(WordPackId.travel, travel.words), 49);
    expect(await packs.addWords(WordPackId.travel, travel.words), 0);
    final topicId = await db.cards.findTopicId('Du lịch');
    final cards = await db.cards.getCards(topicId: topicId);
    expect(cards, hasLength(49));
    final luggage = cards.firstWhere((c) => c['word'] == 'luggage');
    expect(luggage['ipa'], startsWith('/'));
    expect(luggage['example'], 'My luggage is too heavy.');
    expect(await packs.getSavedKeys(), containsAll(travel.words.map((w) => w.key)));
    // Nhiều từ nhưng mỗi ngày vẫn chỉ ra theo mục tiêu, đúng thứ tự trong bộ
    final due = await db.cards.getDueForReviewCards();
    expect([for (final c in due) c['word']].where((w) => w != 'Passport').take(2), ['luggage', 'ticket']);
    expect(due, hasLength(10));
  });

  test('đã xoá chủ đề mặc định thì tạo lại', () async {
    await db.cards.deleteTopic((await db.cards.findTopicId('Công việc'))!);
    final work = (await packs.getPacks())[WordPackId.work.index];
    expect(await packs.addWords(WordPackId.work, work.words.take(3).toList()), 3);
    expect(await db.cards.getCards(topicId: await db.cards.findTopicId('Công việc')), hasLength(3));
  });
}
