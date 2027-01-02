import 'package:word_mate/domain/services/word_forms.dart';

/// Một từ trong bộ từ có sẵn, kèm câu mẫu song ngữ.
class PackWord {
  final String word;
  final String type;
  final String meaning;
  final String sentence;
  final String translation;

  const PackWord({
    required this.word,
    required this.type,
    required this.meaning,
    required this.sentence,
    required this.translation,
  });

  /// Dùng để so với từ người dùng đã lưu.
  String get key => WordForms.normalize(word);
}

enum WordPackId {
  communication('Giao tiếp'),
  work('Công việc'),
  travel('Du lịch'),
  academic('Học thuật');

  /// Tên chủ đề mặc định mà bộ từ được thêm vào.
  final String topicName;

  const WordPackId(this.topicName);

  static WordPackId? ofTopic(String? name) {
    for (final id in values) {
      if (id.topicName == name) return id;
    }
    return null;
  }
}

class WordPack {
  final WordPackId id;
  final List<PackWord> words;

  const WordPack(this.id, this.words);

  /// Mỗi bộ bắt đầu bằng dòng "# tên", mỗi dòng sau là một từ.
  static List<WordPack> parse(String text) {
    final packs = <WordPack>[];
    for (final line in text.split('\n')) {
      if (line.startsWith('# ')) {
        packs.add(WordPack(WordPackId.values.byName(line.substring(2).trim()), []));
      } else if (line.trim().split('\t') case [final word, final type, final meaning, final sentence, final vi]) {
        packs.last.words.add(
          PackWord(word: word, type: type, meaning: meaning, sentence: sentence, translation: vi),
        );
      }
    }
    return packs;
  }
}
