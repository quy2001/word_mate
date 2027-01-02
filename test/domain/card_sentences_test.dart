import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/services/card_sentences.dart';

void main() {
  const fromDictionary = ExampleSentence(text: 'I agree with you.', translation: 'Tôi đồng ý với bạn.', start: 2, end: 7);
  CardSentences pick(String example, {List<ExampleSentence> dictionary = const [fromDictionary], String meaning = 'đồng ý'}) =>
      CardSentences.pick(word: 'agree', meaning: meaning, example: example, dictionary: dictionary);

  test('chưa có ví dụ thì lấy câu trong từ điển', () {
    expect(pick('').all, [fromDictionary]);
    expect(pick('').hint, fromDictionary);
  });

  test('ví dụ trùng câu trong từ điển thì có luôn bản dịch', () {
    expect(pick('I agree with you.').all.single.translation, 'Tôi đồng ý với bạn.');
  });

  test('ví dụ tự viết đứng trước, tìm được từ đã biến đổi', () {
    final own = pick('She agreed at once.\n\nWe agree.');
    expect([for (final s in own.all) s.usedForm], ['agreed', 'agree']);
    expect(own.hint!.text, 'She agreed at once.');
  });

  test('ví dụ làm lộ nghĩa thì không dùng để gợi ý', () {
    expect(pick('agree: đồng ý').hint, fromDictionary);
    expect(pick('agree = dong y', meaning: 'dong y', dictionary: const []).hint, isNull);
    expect(pick('agree: đồng ý').all.single.text, 'agree: đồng ý');
  });

  test('không có câu nào', () {
    final none = pick('', dictionary: const []);
    expect(none.all, isEmpty);
    expect(none.hint, isNull);
  });
}
