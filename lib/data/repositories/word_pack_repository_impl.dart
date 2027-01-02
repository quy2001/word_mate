import 'package:word_mate/data/data_sources/local/app_database.dart';
import 'package:word_mate/data/data_sources/local/local_dictionary.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/repositories/word_pack_repository.dart';
import 'package:word_mate/domain/services/word_forms.dart';

class WordPackRepositoryImpl implements WordPackRepository {
  final CardRepository _cards;
  final DictionaryRepository _dictionary;

  WordPackRepositoryImpl(this._cards, this._dictionary);

  @override
  Future<List<WordPack>> getPacks() => LocalDictionary.readPacks();

  @override
  Future<Set<String>> getSavedKeys() async => {
        for (final card in await _cards.getCards()) WordForms.normalize(card['word'] as String),
      };

  @override
  Future<int> addWords(WordPackId pack, List<PackWord> words) async {
    final saved = await getSavedKeys();
    final cards = [
      for (final w in words)
        if (!saved.contains(w.key))
          (word: w.word, meaning: w.meaning, type: w.type, ipa: await _ipaOf(w.word), example: w.sentence),
    ];
    if (cards.isEmpty) return 0;
    // Người dùng có thể đã xoá hoặc đổi tên chủ đề mặc định
    final topicId = await _cards.findTopicId(pack.topicName) ??
        await _cards.addTopic(
          name: pack.topicName,
          colorHex: AppDatabase.defaultTopics.firstWhere((t) => t['name'] == pack.topicName)['color_hex'] as String,
        );
    await _cards.addCards(cards, topicId: topicId);
    return cards.length;
  }

  Future<String> _ipaOf(String word) async {
    try {
      final whole = (await _dictionary.lookUp(word))?.ipa ?? '';
      if (whole.isNotEmpty || !word.contains(' ')) return whole;
      // Cụm từ không có trong từ điển thì ghép phiên âm từng chữ
      final parts = [for (final w in word.split(' ')) (await _dictionary.lookUp(w))?.ipa ?? ''];
      return parts.contains('') ? '' : '/${parts.map((p) => p.replaceAll('/', '')).join(' ')}/';
    } catch (_) {
      return ''; // thiếu phiên âm vẫn học được
    }
  }
}
