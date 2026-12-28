/// Một từ của người dùng, dùng trong bài tập và phần đặt câu.
class StudyWord {
  final int id;
  final String word;
  final String meaning;
  final String type;
  final String ipa;
  final String example;

  /// Chưa học lần nào.
  final bool isNew;
  final int streak;

  const StudyWord({
    required this.id,
    required this.word,
    required this.meaning,
    this.type = '',
    this.ipa = '',
    this.example = '',
    this.isNew = false,
    this.streak = 0,
  });

  factory StudyWord.fromCard(Map<String, dynamic> card) => StudyWord(
        id: card['card_id'] as int,
        word: (card['word'] as String).trim(),
        meaning: (card['meaning'] as String).trim(),
        type: (card['type'] as String? ?? '').toLowerCase(),
        ipa: card['ipa'] as String? ?? '',
        example: card['example'] as String? ?? '',
        isNew: (card['interval_days'] as int? ?? 0) == 0,
        streak: card['streak'] as int? ?? 0,
      );
}
