/// Định nghĩa tiếng Anh và ví dụ của một loại từ.
class WordSense {
  /// Loại từ theo cách lưu của app: noun, verb, adj, adv.
  final String type;
  final String definition;
  final String example;

  const WordSense({required this.type, required this.definition, this.example = ''});
}

/// Phiên âm, định nghĩa và ví dụ lấy từ từ điển.
class WordDetails {
  final String ipa;
  final List<WordSense> senses;

  const WordDetails({this.ipa = '', this.senses = const []});

  /// Ví dụ đúng với loại từ đã chọn; chưa chọn loại thì lấy ví dụ đầu tiên.
  String exampleFor(String? wordType) {
    final type = switch (wordType?.trim().toLowerCase() ?? '') {
      'adjective' => 'adj',
      'adverb' => 'adv',
      final t => t,
    };
    return senses
        .where((s) => type.isEmpty || s.type == type)
        .map((s) => s.example)
        .firstWhere((e) => e.isNotEmpty, orElse: () => '');
  }
}
