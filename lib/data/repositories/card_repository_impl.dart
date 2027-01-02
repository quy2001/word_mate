import 'package:word_mate/data/data_sources/local/card_dao.dart';
import 'package:word_mate/domain/entities/review_snapshot.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';

class CardRepositoryImpl implements CardRepository {
  final CardDao _dao;

  /// Gọi sau mỗi lượt ôn hoặc hoàn tác, khi số từ đã học có thể đổi.
  final void Function()? onReviewed;

  CardRepositoryImpl(this._dao, {this.onReviewed});

  @override
  Future<int> addCard({
    required String word,
    required String meaning,
    String? type,
    int? topicId,
    String? ipa,
    String? audioPath,
    String? example,
  }) {
    final nowTs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return _dao.insertCard({
      'word': word,
      'meaning': meaning,
      'type': type,
      'topic_id': topicId,
      'ipa': ipa,
      'audio_path': audioPath,
      'example': example,
      'created_at': nowTs,
    });
  }

  @override
  Future<void> addCards(List<NewCard> cards, {required int topicId}) {
    final nowTs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return _dao.insertCards([
      for (final card in cards)
        {
          'word': card.word,
          'meaning': card.meaning,
          'type': card.type,
          'topic_id': topicId,
          'ipa': card.ipa,
          'example': card.example,
          'created_at': nowTs,
        },
    ]);
  }

  @override
  Future<List<Map<String, dynamic>>> getTopics() {
    return _dao.getTopics();
  }

  @override
  Future<int?> findTopicId(String name) => _dao.findTopicId(name);

  @override
  Future<int> addTopic({required String name, String? colorHex}) {
    final nowTs = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return _dao.insertTopic({
      'name': name,
      'created_at': nowTs,
      if (colorHex != null) 'color_hex': colorHex,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getTopicsWithWordCount({String? searchQuery}) {
    return _dao.getTopicsWithWordCount(searchQuery: searchQuery);
  }

  @override
  Future<int> updateTopic({required int topicId, required String name, required String colorHex}) {
    return _dao.updateTopic(topicId, {'name': name, 'color_hex': colorHex});
  }

  @override
  Future<int> deleteTopic(int topicId) {
    return _dao.deleteTopic(topicId);
  }

  @override
  Future<List<Map<String, dynamic>>> getCards({int? topicId, String? searchQuery}) {
    return _dao.getCards(topicId: topicId, searchQuery: searchQuery);
  }

  @override
  Future<Map<String, dynamic>?> getCardById(int cardId) {
    return _dao.getCardById(cardId);
  }

  @override
  Future<int> deleteCard(int cardId) {
    return _dao.deleteCard(cardId);
  }

  @override
  Future<int> updateCard({
    required int cardId,
    required String word,
    required String meaning,
    String? type,
    int? topicId,
    String? ipa,
    String? audioPath,
    String? example,
  }) {
    return _dao.updateCard(cardId, {
      'word': word,
      'meaning': meaning,
      'type': type,
      'topic_id': topicId,
      if (ipa != null) 'ipa': ipa,
      if (audioPath != null) 'audio_path': audioPath,
      if (example != null) 'example': example,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getDueForReviewCards({int limit = 50, int extraNew = 0}) {
    return _dao.getDueForReviewCards(limit: limit, extraNew: extraNew);
  }

  @override
  Future<List<Map<String, dynamic>>> getPracticeCards({int? topicId, List<int>? cardIds, required int limit}) =>
      _dao.getPracticeCards(topicId: topicId, cardIds: cardIds, limit: limit);

  @override
  Future<int> countDueCards() => _dao.countDueCards();

  @override
  Future<void> fillWordDetails(
    int cardId, {
    required String word,
    required String ipa,
    required String example,
  }) {
    return _dao.fillWordDetails(cardId,
        word: word, ipa: ipa, example: example);
  }

  @override
  Future<bool> cardExists({required String word, String? type, int? excludeCardId}) {
    return _dao.cardExists(word: word, type: type, excludeCardId: excludeCardId);
  }

  @override
  Future<void> undoReview(ReviewSnapshot snapshot) async {
    await _dao.undoReview(snapshot);
    onReviewed?.call();
  }

  @override
  Future<ReviewSnapshot?> reviewCard({
    required int cardId,
    required int rating,
    int durationMs = 0,
  }) async {
    final snapshot = await _dao.reviewCard(
      cardId: cardId,
      rating: rating,
      durationMs: durationMs,
    );
    onReviewed?.call();
    return snapshot;
  }
}
