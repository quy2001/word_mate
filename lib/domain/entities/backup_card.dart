/// Một từ trong file sao lưu, kèm tiến độ học nếu có.
class BackupCard {
  final String word;
  final String meaning;
  final String? type;
  final String? topic;
  final String? topicColor;
  final String ipa;
  final String example;
  final String audioPath;
  final int? createdAt;
  final int? nextReviewTs;
  final int intervalDays;
  final double easinessFactor;
  final int streak;
  final List<({int ts, int rating})> reviews;

  /// Câu người dùng tự đặt.
  final List<({int ts, String text})> sentences;

  const BackupCard({
    required this.word,
    required this.meaning,
    this.type,
    this.topic,
    this.topicColor,
    this.ipa = '',
    this.example = '',
    this.audioPath = '',
    this.createdAt,
    this.nextReviewTs,
    this.intervalDays = 0,
    this.easinessFactor = 2.5,
    this.streak = 0,
    this.reviews = const [],
    this.sentences = const [],
  });
}

class ImportResult {
  final int added;

  /// Số từ bỏ qua vì đã có trong app (hoặc lặp lại trong file).
  final int duplicates;

  /// Số dòng thiếu từ hoặc thiếu nghĩa.
  final int invalid;

  const ImportResult({required this.added, required this.duplicates, required this.invalid});
}
