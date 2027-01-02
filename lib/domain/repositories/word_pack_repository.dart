import 'package:word_mate/domain/entities/word_pack.dart';

abstract class WordPackRepository {
  Future<List<WordPack>> getPacks();

  /// [PackWord.key] của mọi từ người dùng đã lưu, ở chủ đề nào cũng tính.
  Future<Set<String>> getSavedKeys();

  /// Thêm [words] vào chủ đề của bộ từ, bỏ qua từ đã lưu. Trả về số từ vừa thêm.
  Future<int> addWords(WordPackId pack, List<PackWord> words);
}
