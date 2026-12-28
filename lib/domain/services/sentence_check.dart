import 'package:word_mate/domain/services/word_forms.dart';

/// Những gì app tự xem được ở câu người học viết. Không chấm ngữ pháp.
class SentenceCheck {
  static const minWords = 4;

  final bool usesWord;
  final bool isLongEnough;

  /// Viết hoa đầu câu và có dấu kết câu.
  final bool isTidy;

  const SentenceCheck({this.usesWord = false, this.isLongEnough = false, this.isTidy = false});

  factory SentenceCheck.of(String sentence, WordForms word) {
    final text = sentence.trim();
    return SentenceCheck(
      usesWord: word.find(text) != null,
      isLongEnough: wordsOf(text).length >= minWords,
      isTidy: RegExp(r'''^["']?[A-Z0-9]''').hasMatch(text) && RegExp(r'''[.!?]["']?$''').hasMatch(text),
    );
  }

  bool get canSave => usesWord && isLongEnough;

  static List<String> wordsOf(String sentence) =>
      [for (final m in RegExp(r"[A-Za-z]+(?:['-][A-Za-z]+)*").allMatches(sentence)) m[0]!];

  /// Các chữ cần soát chính tả. Tên riêng viết hoa giữa câu thì bỏ qua.
  static Set<String> wordsToSpell(String sentence) {
    final words = wordsOf(sentence);
    return {
      for (final (i, w) in words.indexed)
        if (w.length > 1 && (i == 0 || w[0] == w[0].toLowerCase())) w,
    };
  }
}
