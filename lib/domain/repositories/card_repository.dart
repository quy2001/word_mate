import 'package:word_mate/domain/entities/review_snapshot.dart';

typedef NewCard = ({String word, String meaning, String type, String ipa, String example});

abstract class CardRepository {
  Future<int> addCard({
    required String word,
    required String meaning,
    String? type,
    int? topicId,
    String? ipa,
    String? audioPath,
    String? example,
  });

  /// Thêm nhiều từ một lúc: hoặc vào hết, hoặc không từ nào.
  Future<void> addCards(List<NewCard> cards, {required int topicId});
  Future<List<Map<String, dynamic>>> getTopics();
  Future<int?> findTopicId(String name);
  Future<int> addTopic({required String name, String? colorHex});
  Future<List<Map<String, dynamic>>> getTopicsWithWordCount({String? searchQuery});
  Future<int> updateTopic({required int topicId, required String name, required String colorHex});
  Future<int> deleteTopic(int topicId);
  Future<List<Map<String, dynamic>>> getCards({int? topicId, String? searchQuery});
  Future<Map<String, dynamic>?> getCardById(int cardId);
  Future<int> deleteCard(int cardId);
  Future<int> updateCard({
    required int cardId,
    required String word,
    required String meaning,
    String? type,
    int? topicId,
    String? ipa,
    String? audioPath,
    String? example,
  });
  Future<List<Map<String, dynamic>>> getDueForReviewCards({int limit = 50, int extraNew = 0});
  Future<List<Map<String, dynamic>>> getPracticeCards({int? topicId, List<int>? cardIds, required int limit});
  Future<int> countDueCards();
  Future<void> fillWordDetails(
    int cardId, {
    required String word,
    required String ipa,
    required String example,
  });
  Future<bool> cardExists({required String word, String? type, int? excludeCardId});
  Future<ReviewSnapshot?> reviewCard({
    required int cardId,
    required int rating,
    int durationMs = 0,
  });
  Future<void> undoReview(ReviewSnapshot snapshot);
}
