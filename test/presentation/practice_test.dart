import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/presentation/views/practice/practice_cubit.dart';
import 'package:word_mate/presentation/views/use_word/use_word_cubit.dart';

import '../helpers/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestDatabase db;
  late FakeDictionary dictionary;
  useTestDatabase((d) {
    db = d;
    dictionary = FakeDictionary();
  });

  Future<PracticeCubit> start({int? topicId, List<int>? cardIds}) async {
    final cubit = PracticeCubit(db.cards, dictionary);
    await cubit.load(topicId: topicId, cardIds: cardIds);
    return cubit;
  }

  void solve(PracticeCubit cubit) {
    if (cubit.state.current.kind != ExerciseKind.introduce) cubit.answer(cubit.state.current.answer);
    cubit.next();
  }

  test('làm đúng hết thì mỗi từ chỉ tính một lượt ôn', () async {
    final ids = [
      for (final w in ['decision', 'window']) await db.cards.addCard(word: w, meaning: 'nghĩa $w', type: 'noun'),
    ];
    final cubit = await start(cardIds: ids);
    while (cubit.state.status == PracticeStatus.active) {
      solve(cubit);
    }
    await cubit.close();
    expect(cubit.state.missed, isEmpty);
    expect(await db.reviewCount(), 2);
    for (final id in ids) {
      expect((await db.card(id))['streak'], 1);
    }
  });

  test('sai một câu là chưa nhớ, làm lại đúng cũng không ghi đè; bấm hai lần chỉ tính một', () async {
    final id = await db.cards.addCard(word: 'decision', meaning: 'quyết định', type: 'noun');
    await db.cards.reviewCard(cardId: id, rating: 5);
    await db.makeDue(id);
    final cubit = await start(cardIds: [id]);
    final before = cubit.state.exercises.length;
    cubit
      ..giveUp()
      ..answer('decision');
    expect(cubit.state.isCorrect, isFalse);
    expect(cubit.state.exercises, hasLength(before + 1));
    cubit.next();
    while (cubit.state.status == PracticeStatus.active) {
      solve(cubit);
    }
    await cubit.close();
    expect(await db.reviewCount(), 2);
    expect((await db.card(id))['streak'], 0);
  });

  test('sai hết vẫn có điểm dừng, mỗi câu chỉ hỏi lại một lần', () async {
    final id = await db.cards.addCard(word: 'decision', meaning: 'quyết định', type: 'noun');
    final cubit = await start(cardIds: [id]);
    final questions = cubit.state.exercises.where((e) => e.kind != ExerciseKind.introduce).length;
    var answered = 0;
    while (cubit.state.status == PracticeStatus.active) {
      if (cubit.state.current.kind != ExerciseKind.introduce) {
        cubit.giveUp();
        answered++;
      }
      cubit.next();
    }
    expect(answered, questions * 2);
    await cubit.close();
    expect(await db.reviewCount(), 1);
  });

  test('gõ gần đúng được sửa một lần; không nghe được thì đổi sang viết theo nghĩa', () async {
    final id = await db.cards.addCard(word: 'decision', meaning: 'quyết định', type: 'noun');
    var heard = false, typed = false;
    for (var i = 0; i < 12 && !(heard && typed); i++) {
      final cubit = await start(cardIds: [id]);
      while (cubit.state.status == PracticeStatus.active) {
        if (cubit.state.current.kind == ExerciseKind.listen) {
          heard = true;
          cubit.skipListening();
          expect(cubit.state.current.kind, ExerciseKind.typeWord);
        }
        if (cubit.state.current.kind == ExerciseKind.typeWord) {
          typed = true;
          cubit.answer('decison');
          expect((cubit.state.isAnswered, cubit.state.closeTries), (false, 1));
        }
        solve(cubit);
      }
      expect(cubit.state.missed, isEmpty);
      await cubit.close();
    }
    expect((heard, typed), (true, true));
  });

  test('chọn từ: đến hạn trước, từ mới chỉ trong giới hạn hôm nay, đúng chủ đề', () async {
    expect((await start()).state.status, PracticeStatus.empty);
    final learned = await db.cards.addCard(word: 'learned', meaning: 'm1', topicId: 1);
    final due = await db.cards.addCard(word: 'due', meaning: 'm2');
    for (final id in [learned, due]) {
      await db.cards.reviewCard(cardId: id, rating: 5);
    }
    await db.makeDue(due);
    for (var i = 0; i < 12; i++) {
      await db.cards.addCard(word: 'new$i', meaning: 'n$i');
    }
    final open = await db.cards.getPracticeCards(limit: 30);
    expect([for (final c in open.take(2)) c['word']], ['due', 'learned']);
    expect(open, hasLength(2 + 8)); // mục tiêu 10 từ, đã học 2
    expect(await db.cards.getPracticeCards(topicId: 1, limit: 30), hasLength(1));
    expect(await db.cards.getPracticeCards(topicId: -1, limit: 30), hasLength(13));
  });

  test('từ điển hỏng thì vẫn làm được bài', () async {
    await db.cards.addCard(word: 'decision', meaning: 'quyết định');
    dictionary.isBroken = true;
    final cubit = await start();
    expect(cubit.state.status, PracticeStatus.active);
    await cubit.close();
  });

  test('đặt câu: soát từ, chính tả, lưu; từ chưa có câu được ưu tiên', () async {
    final a = await db.cards.addCard(word: 'decision', meaning: 'quyết định');
    final b = await db.cards.addCard(word: 'window', meaning: 'cửa sổ');
    await db.sentences.add(cardId: b, text: 'Open the window please.');
    final cubit = UseWordCubit(db.sentences, dictionary);
    await cubit.load();
    expect([for (final w in cubit.state.words) w.id], [a, b]);
    await cubit.save('I have no idea.');
    expect(await db.sentences.ofCard(a), isEmpty);
    dictionary.notFound = true;
    await cubit.edit('It was a hrad decision.');
    expect(cubit.state.unknownWords, contains('hrad'));
    expect(cubit.state.unknownWords, isNot(contains('decision')));
    await cubit.save('  It was a   hard decision. ');
    expect((await db.sentences.ofCard(a)).single.text, 'It was a hard decision.');
    expect(cubit.state.status, UseWordStatus.saved);
    await cubit.next();
    await cubit.next(); // bỏ qua từ cuối
    expect((cubit.state.status, cubit.state.savedCount), (UseWordStatus.finished, 1));
    await cubit.close();
    // Xoá từ thì câu cũng mất theo
    await db.cards.deleteCard(a);
    expect(await db.sentences.ofCard(a), isEmpty);
  });

  test('nâng cấp từ bản cũ: có thêm bảng câu, dữ liệu còn nguyên', () async {
    final id = await db.cards.addCard(word: 'decision', meaning: 'quyết định');
    final raw = await db.app.database;
    await raw.execute('DROP TABLE Sentences');
    await raw.execute('PRAGMA user_version = 2');
    await db.reopen();
    expect((await db.card(id))['word'], 'decision');
    await db.sentences.add(cardId: id, text: 'A good decision.');
    expect(await db.sentences.ofCard(id), hasLength(1));
    expect(await db.homeDao.hasStudiedToday(), isTrue);
  });
}
