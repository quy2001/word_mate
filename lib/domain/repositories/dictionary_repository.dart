import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/services/word_details.dart';

/// Một nghĩa tiếng Việt gợi ý cho từ đang nhập.
class MeaningSuggestion {
  final String text;

  /// Loại từ theo cách lưu của app: noun, verb, adj, adv, other.
  final String type;

  const MeaningSuggestion(this.text, this.type);
}

abstract class DictionaryRepository {
  /// Phiên âm, định nghĩa, ví dụ của [word]; null khi từ điển không có từ này.
  Future<WordDetails?> lookUp(String word);

  /// Nghĩa tiếng Việt của [word], thông dụng đứng trước. Không có thì trả về rỗng.
  Future<List<MeaningSuggestion>> suggestMeanings(String word);

  /// Câu mẫu có dùng [word]. Câu có bản dịch chứa đúng nghĩa [meaning] đứng trước.
  Future<List<ExampleSentence>> examples(String word, {String meaning = '', int limit = 3});
}
