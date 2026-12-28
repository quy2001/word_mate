import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/domain/usecases/add_card_usecase.dart';
import 'package:word_mate/domain/usecases/update_card_usecase.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_bloc.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_event.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_state.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_bloc.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_event.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_state.dart';
import 'package:word_mate/presentation/views/flash_card/bloc/flash_card_bloc.dart';
import 'package:word_mate/presentation/views/flash_card/bloc/flash_card_event.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_bloc.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_event.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_state.dart';

import '../helpers/test_database.dart';

void main() {
  late TestDatabase db;
  late FakeDictionary dictionary;
  useTestDatabase((d) {
    db = d;
    dictionary = FakeDictionary();
  });

  group('FlashCardBloc', () {
    test('hoàn tác khôi phục lịch ôn và xoá lượt ôn', () async {
      final id = await db.cards.addCard(word: 'a', meaning: 'm');
      final before = await db.card(id);
      final bloc = FlashCardBloc(db.cards)..add(LoadFlashCards());
      await settle();
      bloc.add(SwipeCardEvent(isKnown: false));
      await settle();
      expect(await db.reviewCount(), 1);
      bloc.add(UndoSwipeEvent());
      await settle();
      expect(await db.card(id), before);
      expect(await db.reviewCount(), 0);
      expect(bloc.state.currentIndex, 0);
      await bloc.close();
    });

    test('vuốt, hoàn tác, vuốt lại thật nhanh chỉ tính lượt cuối', () async {
      final id = await db.cards.addCard(word: 'a', meaning: 'm');
      final bloc = FlashCardBloc(db.cards)..add(LoadFlashCards());
      await settle();
      bloc
        ..add(SwipeCardEvent(isKnown: false))
        ..add(UndoSwipeEvent())
        ..add(SwipeCardEvent(isKnown: true));
      await settle();
      final card = await db.card(id);
      expect((card['streak'], card['easiness_factor']), (1, 2.5));
      expect(await db.reviewCount(), 1);
      await bloc.close();
    });
  });

  test('ôn quá giới hạn một phiên thì báo còn bao nhiêu từ và ôn tiếp được', () async {
    for (var i = 0; i < 52; i++) {
      await db.cards.addCard(word: 'w$i', meaning: 'm');
    }
    await (await db.app.database).insert('AppSettings', {'key': 'daily_goal', 'value': '100'});
    final bloc = FlashCardBloc(db.cards)..add(LoadFlashCards(isReviewMode: true));
    await settle();
    expect(bloc.state.cards, hasLength(50));
    for (var i = 0; i < 50; i++) {
      bloc.add(SwipeCardEvent(isKnown: i.isEven));
    }
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(bloc.state.remainingDue, 2);
    bloc.add(LoadFlashCards(isReviewMode: true));
    await settle();
    expect((bloc.state.cards.length, bloc.state.remainingDue), (2, 0));
    await bloc.close();
  });

  group('WordDetailBloc', () {
    Future<WordDetailBloc> open(int id) async {
      final bloc = WordDetailBloc(db.cards, dictionary)
        ..add(LoadWordDetailEvent(id));
      await settle();
      addTearDown(bloc.close);
      return bloc;
    }

    test('từ chưa có phiên âm được bổ sung phiên âm khi mở lại', () async {
      final id = await db.cards.addCard(word: 'fast', meaning: 'nhanh', type: 'adj', example: 'của tôi');
      final bloc = await open(id);
      expect(bloc.state.cardData!['ipa'], '/fast/');
      final card = await db.card(id);
      expect(card['example'], 'của tôi'); // không ghi đè dữ liệu đã có
    });

    test('đã đủ dữ liệu thì không tra lại, từ điển lỗi vẫn xem được từ', () async {
      final full = await db.cards.addCard(word: 'cat', meaning: 'mèo', ipa: '/kæt/');
      await open(full);
      expect(dictionary.lookups, isEmpty);
      dictionary.isBroken = true;
      final bloc = await open(await db.cards.addCard(word: 'dog', meaning: 'chó'));
      expect(bloc.state.cardData!['word'], 'dog');
      expect(bloc.state.status, WordDetailStatus.success);
    });
  });

  group('AddWordBloc', () {
    Future<AddWordBloc> submit(String word, String? type) async {
      final bloc = AddWordBloc(
        AddCardUseCase(db.cards), db.cards, dictionary);
      bloc
        ..add(UpdateWordEvent(word))
        ..add(const UpdateMeaningEvent('nghĩa'));
      if (type != null) bloc.add(SelectWordTypeEvent(type));
      await settle();
      bloc.add(SubmitWordEvent());
      await settle();
      addTearDown(bloc.close);
      return bloc;
    }

    test('lấy đúng ví dụ cho tính từ, trạng từ và khi không chọn loại', () async {
      await submit('fast', 'adj');
      await submit('fast', 'adv');
      await submit('fast', null);
      final cards = await db.cardDao.getCards();
      expect(
        {for (final c in cards) c['type']: c['example']},
        {'adj': 'fast adj example', 'adv': 'fast adv example', null: 'fast noun example'},
      );
      expect(cards.first['ipa'], '/fast/');
    });

    test('không lưu từ trùng, và xoá báo lỗi khi sửa lại', () async {
      await submit('fast', 'adj');
      final bloc = await submit('FAST', 'adj');
      expect(bloc.state.status, AddWordStatus.duplicate);
      expect(await db.cardDao.getCards(), hasLength(1));
      bloc.add(const UpdateWordEvent('faster'));
      await settle();
      expect(bloc.state.status, AddWordStatus.initial);
    });

    test('lưu và thêm từ khác: giữ chủ đề, xoá các ô còn lại', () async {
      final bloc = AddWordBloc(
        AddCardUseCase(db.cards), db.cards, dictionary);
      addTearDown(bloc.close);
      bloc
        ..add(const LoadTopicsEvent(preSelectedTopicId: 2))
        ..add(const UpdateWordEvent('cat'))
        ..add(const UpdateMeaningEvent('mèo'))
        ..add(const SelectWordTypeEvent('noun'));
      await settle();
      bloc.add(const SubmitWordEvent(addAnother: true));
      await settle();
      final s = bloc.state;
      expect((s.word, s.meaning, s.selectedType, s.selectedTopicId), ('', '', null, 2));
      expect(s.savedWords, ['cat']);
      expect(s.topics, hasLength(6));
      expect((await db.cardDao.getCards()).single['topic_id'], 2);
    });

    test('tạo chủ đề trùng tên thì chọn chủ đề đã có', () async {
      final bloc = AddWordBloc(
        AddCardUseCase(db.cards), db.cards, dictionary);
      addTearDown(bloc.close);
      bloc.add(const AddNewTopicEvent('du lịch'));
      await settle();
      expect(bloc.state.selectedTopicId, await db.cards.findTopicId('Du lịch'));
      expect(await db.cards.getTopics(), hasLength(6));
    });

    test('từ điển lỗi vẫn lưu được từ', () async {
      dictionary.isBroken = true;
      final bloc = await submit('fast', 'adj');
      expect(bloc.state.status, AddWordStatus.success);
    });
  });

  group('AddWordBloc tra từ khi nhập', () {
    late AddWordBloc bloc;
    setUp(() {
      bloc = AddWordBloc(
        AddCardUseCase(db.cards), db.cards, dictionary);
      addTearDown(bloc.close);
    });
    Future<void> pause() => Future<void>.delayed(AddWordBloc.lookupDelay + const Duration(milliseconds: 100));

    test('chỉ tra sau khi ngừng gõ, lưu đúng ví dụ của loại từ', () async {
      for (final w in ['fa', 'fas', 'fast']) {
        bloc.add(UpdateWordEvent(w));
        await settle();
      }
      await pause();
      expect(dictionary.lookups, ['fast']);
      expect(bloc.state.lookupStatus, LookupStatus.found);
      expect(bloc.state.details!.senses.map((s) => s.type), ['noun', 'adj', 'adv']);

      bloc
        ..add(const SelectWordTypeEvent('adj'))
        ..add(const UpdateMeaningEvent('nhanh'));
      await settle();
      bloc.add(SubmitWordEvent());
      await settle();
      expect(bloc.state.status, AddWordStatus.success);
      expect((await db.cardDao.getCards()).single['example'], 'fast adj example');
    });

    test('từ không có trong từ điển thì báo, sửa từ thì xoá kết quả cũ', () async {
      dictionary.notFound = true;
      bloc.add(const UpdateWordEvent('fasst'));
      await pause();
      expect(bloc.state.lookupStatus, LookupStatus.notFound);

      dictionary.notFound = false;
      bloc.add(const UpdateWordEvent('fast'));
      await settle();
      expect(bloc.state.lookupStatus, LookupStatus.none);
      await pause();
      expect(bloc.state.lookupStatus, LookupStatus.found);
    });
  });

  group('EditWordBloc', () {
    late int id;
    Future<EditWordBloc> open() async {
      id = await db.cards.addCard(
        word: 'cat', meaning: 'mèo', type: 'noun',
        ipa: '/kæt/', audioPath: 'https://audio/cat.mp3', example: 'a cat');
      final bloc = EditWordBloc(
        UpdateCardUseCase(db.cards), db.cards, dictionary)
        ..add(InitEditWordEvent(await db.card(id)));
      await settle();
      addTearDown(bloc.close);
      return bloc;
    }

    test('đổi từ thì thay toàn bộ phiên âm, âm thanh, ví dụ', () async {
      final bloc = await open();
      bloc..add(const UpdateEditWordTextEvent('dog'))..add(const SubmitEditWordEvent());
      await settle();
      final card = await db.card(id);
      expect(card['ipa'], '/dog/');
      expect(card['audio_path'], ''); // đường dẫn cũ là của từ cũ
      expect(card['example'], 'dog noun example');
    });

    test('đổi từ khi từ điển lỗi thì xoá dữ liệu cũ, không giữ sai', () async {
      dictionary.isBroken = true;
      final bloc = await open();
      bloc..add(const UpdateEditWordTextEvent('dog'))..add(const SubmitEditWordEvent());
      await settle();
      final card = await db.card(id);
      expect((card['word'], card['ipa'], card['audio_path'], card['example']), ('dog', '', '', ''));
    });

    test('chỉ đổi nghĩa thì giữ nguyên dữ liệu từ điển', () async {
      final bloc = await open();
      bloc..add(const UpdateEditMeaningTextEvent('con mèo'))..add(const SubmitEditWordEvent());
      await settle();
      final card = await db.card(id);
      expect((card['meaning'], card['ipa'], card['example']), ('con mèo', '/kæt/', 'a cat'));
    });

    test('sửa nghĩa thì không tra lại, dù từ chưa có ví dụ', () async {
      final bloc = await open();
      await (await db.app.database).update('Cards', {'example': ''});
      bloc.add(InitEditWordEvent(await db.card(id)));
      bloc..add(const UpdateEditMeaningTextEvent('con mèo'))..add(const SubmitEditWordEvent());
      await settle();
      expect(bloc.state.status, EditWordStatus.success);
      expect(dictionary.lookups, isEmpty);
    });

    test('tự viết ví dụ, giữ nguyên cả khi đổi từ', () async {
      final bloc = await open();
      bloc
        ..add(const UpdateEditWordTextEvent('dog'))
        ..add(const UpdateEditExampleEvent('My dog is big.'))
        ..add(const SubmitEditWordEvent());
      await settle();
      final card = await db.card(id);
      expect((card['ipa'], card['example']), ('/dog/', 'My dog is big.'));
    });

    test('bỏ chọn được loại từ', () async {
      final bloc = await open();
      bloc..add(const SelectEditWordTypeEvent('Noun'))..add(const SubmitEditWordEvent());
      await settle();
      expect((await db.card(id))['type'], isNull);
    });

    test('không cho đổi thành từ đã có', () async {
      await db.cards.addCard(word: 'dog', meaning: 'chó', type: 'noun');
      final bloc = await open();
      bloc..add(const UpdateEditWordTextEvent('dog'))..add(const SubmitEditWordEvent());
      await settle();
      expect(bloc.state.status, EditWordStatus.duplicate);
      expect((await db.card(id))['word'], 'cat');
    });
  });
}
