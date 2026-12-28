import 'package:flutter/services.dart';
import 'package:word_mate/l10n/app_localizations.dart';

class AppUtils {
  /// Localize word type (noun, verb, adj, adv, other)
  static String getLocalizedWordType(String? type, AppLocalizations l10n) {
    if (type == null || type.trim().isEmpty) return '';
    final lower = type.trim().toLowerCase();
    switch (lower) {
      case 'noun':
        return l10n.typeNoun;
      case 'verb':
        return l10n.typeVerb;
      case 'adj':
      case 'adjective':
        return l10n.typeAdj;
      case 'adv':
      case 'adverb':
        return l10n.typeAdv;
      case 'other':
        return l10n.typeOther;
      default:
        return type;
    }
  }

  /// Localize default topic name
  static String getLocalizedTopicName({
    required int? topicId,
    required String? rawName,
    required AppLocalizations l10n,
  }) {
    if (topicId == -1 ||
        rawName?.trim().toLowerCase() == 'khác' ||
        rawName?.trim().toLowerCase() == 'other') {
      return l10n.otherTopic;
    }
    final lower = rawName?.trim().toLowerCase();
    switch (lower) {
      case 'giao tiếp':
      case 'communication':
        return l10n.topicCommunication;
      case 'đời sống':
      case 'daily life':
        return l10n.topicDailyLife;
      case 'công việc':
      case 'work':
      case 'work & career':
        return l10n.topicWork;
      case 'du lịch':
      case 'travel':
        return l10n.topicTravel;
      case 'học thuật':
      case 'academic':
      case 'academic & ielts':
        return l10n.topicAcademic;
      default:
        return rawName ?? '';
    }
  }
}

/// So khớp tìm kiếm cho chữ tiếng Việt.
class VietnameseText {
  VietnameseText._();

  static final Map<String, String> _baseLetters = {
    for (final e in EnglishWordInputFormatter._telex.entries) e.key: e.value.$1,
  };

  static String removeAccents(String text) => text
      .toLowerCase()
      .split('')
      .map((c) => _baseLetters[c] ?? c)
      .join();

  /// Gõ không dấu thì tìm bỏ qua dấu ("meo" ra "mèo"), gõ có dấu thì tìm đúng dấu.
  static bool matches(String text, String query) {
    final q = query.trim().toLowerCase();
    if (q != removeAccents(q)) return text.toLowerCase().contains(q);
    return removeAccents(text).contains(q);
  }
}

/// Formatter for English word input fields.
///
/// Bộ gõ Telex tiếng Việt gộp phím thành ký tự có dấu ("oo" -> "ô",
/// "tes" -> "té"). Formatter khôi phục lại đúng các phím đã gõ, thay vì xoá ký
/// tự có dấu. Với văn bản dán vào ("café") thì chỉ bỏ dấu.
class EnglishWordInputFormatter extends TextInputFormatter {
  const EnglishWordInputFormatter();

  /// Các biến thể theo thứ tự: không dấu, sắc, huyền, hỏi, ngã, nặng.
  static const _toneKeys = ['', 's', 'f', 'r', 'x', 'j'];

  /// Nguyên âm -> (chữ gốc, phím tạo mũ/móc).
  static const _vowelRows = {
    'aáàảãạ': ('a', ''),
    'ăắằẳẵặ': ('a', 'w'),
    'âấầẩẫậ': ('a', 'a'),
    'eéèẻẽẹ': ('e', ''),
    'êếềểễệ': ('e', 'e'),
    'iíìỉĩị': ('i', ''),
    'oóòỏõọ': ('o', ''),
    'ôốồổỗộ': ('o', 'o'),
    'ơớờởỡợ': ('o', 'w'),
    'uúùủũụ': ('u', ''),
    'ưứừửữự': ('u', 'w'),
    'yýỳỷỹỵ': ('y', ''),
  };

  /// Ký tự có dấu -> (chữ gốc, các phím Telex được gõ thêm).
  static final Map<String, (String, String)> _telex = {
    'đ': ('d', 'd'),
    for (final row in _vowelRows.entries)
      for (var tone = 0; tone < _toneKeys.length; tone++)
        if (row.value.$2.isNotEmpty || tone > 0)
          row.key[tone]: (row.value.$1, row.value.$2 + _toneKeys[tone]),
  };

  static const _punctuation = {
    '\u2018': "'",
    '\u2019': "'",
    '\u201C': '"',
    '\u201D': '"',
    '\u2013': '-',
    '\u2014': '-',
    '\u2026': '...',
    '\u00A0': ' ',
  };

  /// Vần tiếng Việt dài nhất mà bộ gõ có thể thay trong một lần gõ phím.
  static const _maxTelexSegment = 4;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.codeUnits.every(_isPrintableAscii)) return newValue;

    final cursor = newValue.selection.isValid
        ? newValue.selection.end.clamp(0, text.length)
        : text.length;
    final isTyping = _isTelexTyping(oldValue.text, text);

    final out = StringBuffer();
    var pendingKeys = '';
    var newCursor = 0;

    for (var i = 0; i <= text.length; i++) {
      if (i == cursor) {
        // Phím dấu luôn là phím vừa gõ nên nằm ngay tại con trỏ.
        out.write(pendingKeys);
        pendingKeys = '';
        newCursor = out.length;
      }
      if (i == text.length) break;

      final char = text[i];
      final lower = char.toLowerCase();
      final isUpper = char != lower;
      final telex = _telex[lower];

      if (telex != null) {
        final (base, keys) = telex;
        final hadBase = i < oldValue.text.length &&
            oldValue.text[i].toLowerCase() == base;
        if (isTyping && lower == 'ư' && !hadBase) {
          // Telex trên iOS đổi phím "w" đứng một mình thành "ư".
          out.write(isUpper ? 'W' : 'w');
          continue;
        }
        out.write(isUpper ? base.toUpperCase() : base);
        if (isTyping) {
          final isAllCaps = isUpper && i > 0 && _isUpperLetter(text[i - 1]);
          final typed = isAllCaps ? keys.toUpperCase() : keys;
          if (i < cursor) {
            pendingKeys += typed;
          } else {
            out.write(typed);
          }
        }
      } else if (_punctuation.containsKey(char)) {
        out.write(_punctuation[char]);
      } else if (_isPrintableAscii(char.codeUnitAt(0))) {
        out.write(char);
      }
    }

    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(offset: newCursor),
    );
  }

  /// Phân biệt gõ phím với dán: bộ gõ chỉ thay một đoạn ngắn, bắt đầu từ
  /// nguyên âm hoặc chữ "đ".
  static bool _isTelexTyping(String oldText, String newText) {
    var start = 0;
    while (start < oldText.length &&
        start < newText.length &&
        oldText[start] == newText[start]) {
      start++;
    }
    var end = newText.length;
    var oldEnd = oldText.length;
    while (end > start &&
        oldEnd > start &&
        newText[end - 1] == oldText[oldEnd - 1]) {
      end--;
      oldEnd--;
    }
    if (end <= start || end - start > _maxTelexSegment) return false;
    final first = newText[start].toLowerCase();
    return 'aeiouy'.contains(first) || _telex.containsKey(first);
  }

  static bool _isPrintableAscii(int codeUnit) =>
      codeUnit >= 0x20 && codeUnit <= 0x7E;

  static bool _isUpperLetter(String char) => char != char.toLowerCase();
}
