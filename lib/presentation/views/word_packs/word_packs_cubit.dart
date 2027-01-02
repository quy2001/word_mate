import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/domain/repositories/word_pack_repository.dart';

enum WordPacksStatus { loading, ready, error }

class WordPacksState extends Equatable {
  final WordPacksStatus status;
  final List<WordPack> packs;

  /// Từ người dùng đã lưu, xem [PackWord.key].
  final Set<String> saved;
  final bool isAdding;

  const WordPacksState({
    this.status = WordPacksStatus.loading,
    this.packs = const [],
    this.saved = const {},
    this.isAdding = false,
  });

  int savedIn(WordPack pack) => pack.words.where((w) => saved.contains(w.key)).length;

  WordPacksState adding(bool value) =>
      WordPacksState(status: status, packs: packs, saved: saved, isAdding: value);

  @override
  List<Object?> get props => [status, packs, saved, isAdding];
}

class WordPacksCubit extends Cubit<WordPacksState> {
  final WordPackRepository _repository;

  WordPacksCubit(this._repository) : super(const WordPacksState());

  Future<void> load() async {
    emit(const WordPacksState());
    try {
      final (packs, saved) = await (_repository.getPacks(), _repository.getSavedKeys()).wait;
      if (!isClosed) emit(WordPacksState(status: WordPacksStatus.ready, packs: packs, saved: saved));
    } catch (e, stackTrace) {
      if (isClosed) return;
      addError(e, stackTrace);
      emit(const WordPacksState(status: WordPacksStatus.error));
    }
  }

  /// Trả về số từ vừa thêm, null nếu lưu không được.
  Future<int?> add(WordPack pack, List<PackWord> words) async {
    if (state.isAdding) return null;
    emit(state.adding(true));
    try {
      return await _repository.addWords(pack.id, words);
    } catch (e, stackTrace) {
      if (!isClosed) addError(e, stackTrace);
      return null;
    } finally {
      if (!isClosed) emit(state.adding(false));
    }
  }
}
