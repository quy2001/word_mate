import 'package:word_mate/data/data_sources/local/sentence_dao.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/repositories/sentence_repository.dart';

class SentenceRepositoryImpl implements SentenceRepository {
  final SentenceDao _dao;

  SentenceRepositoryImpl(this._dao);

  @override
  Future<int> add({required int cardId, required String text}) => _dao.insert(cardId: cardId, text: text);

  @override
  Future<void> delete(int id) => _dao.delete(id);

  @override
  Future<List<OwnSentence>> ofCard(int cardId) async => [
        for (final row in await _dao.ofCard(cardId))
          OwnSentence(id: row['sentence_id'] as int, text: row['text'] as String),
      ];

  @override
  Future<List<StudyWord>> wordsToUse({int? topicId, List<int>? cardIds, int limit = 5}) async => [
        for (final row in await _dao.wordsToUse(topicId: topicId, cardIds: cardIds, limit: limit))
          StudyWord.fromCard(row),
      ];
}
