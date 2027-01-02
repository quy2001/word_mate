import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/services/word_forms.dart';

/// Chọn câu mẫu cho thẻ từ: ví dụ người dùng đã lưu đứng trước, không có thì lấy
/// câu trong từ điển.
class CardSentences {
  /// Các câu hiện ở mặt sau.
  final List<ExampleSentence> all;

  /// Câu tiếng Anh gợi ý ở mặt trước, không làm lộ nghĩa. Null khi không có.
  final ExampleSentence? hint;

  const CardSentences({this.all = const [], this.hint});

  factory CardSentences.pick({
    required String word,
    required String meaning,
    required String example,
    required List<ExampleSentence> dictionary,
  }) {
    final forms = WordForms(word);
    final own = [
      for (final line in example.split('\n').map((l) => l.trim()))
        if (line.isNotEmpty)
          dictionary.where((s) => s.text == line).firstOrNull ?? _mark(line, forms),
    ];
    final all = own.isNotEmpty ? own : dictionary.take(1).toList();
    return CardSentences(
      all: all,
      hint: [...all, ...dictionary].where((s) => !_revealsMeaning(s.text, meaning)).firstOrNull,
    );
  }

  static ExampleSentence _mark(String text, WordForms forms) {
    final at = forms.find(text);
    return ExampleSentence(text: text, start: at?.start ?? 0, end: at?.end ?? 0);
  }

  static final _vietnamese = RegExp('[ăđơưạảãấầẩẫậắằẳẵặẹẻẽếềểễệỉĩịọỏõốồổỗộớờởỡợụủũứừửữựỳỵỷỹ]', caseSensitive: false);

  static bool _revealsMeaning(String text, String meaning) {
    final answer = meaning.trim().toLowerCase();
    return _vietnamese.hasMatch(text) || (answer.length > 1 && text.toLowerCase().contains(answer));
  }
}
