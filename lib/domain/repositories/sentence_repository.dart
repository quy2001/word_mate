import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/study_word.dart';

/// Câu người dùng tự đặt với các từ đang học.
abstract class SentenceRepository {
  Future<int> add({required int cardId, required String text});
  Future<void> delete(int id);

  /// Câu của một từ, mới viết đứng trước.
  Future<List<OwnSentence>> ofCard(int cardId);

  /// Các từ nên đặt câu: đã học mà chưa có câu nào đứng trước.
  Future<List<StudyWord>> wordsToUse({int? topicId, List<int>? cardIds, int limit = 5});
}
