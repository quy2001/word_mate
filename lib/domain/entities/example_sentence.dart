/// Câu mẫu có dùng từ đang học, kèm vị trí của từ trong câu.
class ExampleSentence {
  final String text;

  /// Bản dịch tiếng Việt, rỗng khi nguồn không có.
  final String translation;
  final int start;
  final int end;

  const ExampleSentence({required this.text, this.translation = '', required this.start, required this.end});

  /// Từ đúng như trong câu, có thể đã biến đổi.
  String get usedForm => text.substring(start, end);
}

/// Câu người dùng tự đặt.
class OwnSentence {
  final int id;
  final String text;

  const OwnSentence({required this.id, required this.text});
}
