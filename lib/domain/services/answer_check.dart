import 'dart:math';

import 'package:word_mate/domain/services/word_forms.dart';

enum AnswerResult {
  correct,

  /// Chỉ sai một chữ: cho sửa lại, chưa tính là sai.
  close,
  wrong,
}

/// Chấm câu trả lời gõ tay.
class AnswerCheck {
  AnswerCheck._();

  /// Từ ngắn hơn mức này thì sai một chữ đã thành từ khác.
  static const _minLengthForClose = 5;

  static AnswerResult check(String given, String expected) {
    final a = _plain(given), b = _plain(expected);
    if (a == b) return AnswerResult.correct;
    return b.length >= _minLengthForClose && _isOneTypoAway(a, b) ? AnswerResult.close : AnswerResult.wrong;
  }

  static String _plain(String text) => WordForms.normalize(text.replaceAll('-', ' '))
      .replaceAll(RegExp(r'''[.,!?;:"]'''), '')
      .trim();

  /// Thừa, thiếu, nhầm một chữ, hoặc đảo hai chữ cạnh nhau.
  static bool _isOneTypoAway(String a, String b) {
    if ((a.length - b.length).abs() > 1) return false;
    var i = 0;
    while (i < min(a.length, b.length) && a[i] == b[i]) {
      i++;
    }
    String from(String s, int n) => n <= s.length ? s.substring(n) : '';
    return from(a, i + 1) == from(b, i + 1) ||
        from(a, i) == from(b, i + 1) ||
        from(a, i + 1) == from(b, i) ||
        (i + 1 < a.length &&
            i + 1 < b.length &&
            a[i] == b[i + 1] &&
            a[i + 1] == b[i] &&
            from(a, i + 2) == from(b, i + 2));
  }
}
