import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/repositories/sentence_repository.dart';
import 'package:word_mate/domain/services/sentence_check.dart';
import 'package:word_mate/domain/services/word_forms.dart';

enum UseWordStatus { loading, empty, writing, saved, finished, error }

class UseWordState extends Equatable {
  final UseWordStatus status;
  final List<StudyWord> words;
  final int index;
  final List<ExampleSentence> examples;
  final SentenceCheck check;

  /// Chữ không có trong từ điển, có thể sai chính tả.
  final List<String> unknownWords;

  /// Câu vừa lưu của từ hiện tại.
  final String savedText;
  final int savedCount;
  final bool isSaving;
  final bool saveFailed;

  const UseWordState({
    this.status = UseWordStatus.loading,
    this.words = const [],
    this.index = 0,
    this.examples = const [],
    this.check = const SentenceCheck(),
    this.unknownWords = const [],
    this.savedText = '',
    this.savedCount = 0,
    this.isSaving = false,
    this.saveFailed = false,
  });

  StudyWord get word => words[index];
  bool get isLast => index + 1 >= words.length;

  UseWordState copyWith({
    UseWordStatus? status,
    List<ExampleSentence>? examples,
    SentenceCheck? check,
    List<String>? unknownWords,
    String? savedText,
    int? savedCount,
    bool? isSaving,
    bool? saveFailed,
  }) =>
      UseWordState(
        status: status ?? this.status,
        words: words,
        index: index,
        examples: examples ?? this.examples,
        check: check ?? this.check,
        unknownWords: unknownWords ?? this.unknownWords,
        savedText: savedText ?? this.savedText,
        savedCount: savedCount ?? this.savedCount,
        isSaving: isSaving ?? this.isSaving,
        saveFailed: saveFailed ?? this.saveFailed,
      );

  @override
  List<Object?> get props =>
      [status, words, index, examples, check, unknownWords, savedText, savedCount, isSaving, saveFailed];
}

/// Đặt câu với từng từ: xem câu mẫu, viết, app soát những gì tự soát được.
class UseWordCubit extends Cubit<UseWordState> {
  final SentenceRepository _sentences;
  final DictionaryRepository _dictionary;

  /// Tăng mỗi lần chữ đổi, để kết quả soát cũ về muộn không đè lên câu mới.
  int _edits = 0;

  UseWordCubit(this._sentences, this._dictionary) : super(const UseWordState());

  Future<void> load({int? topicId, List<int>? cardIds}) async {
    emit(const UseWordState());
    try {
      final words = await _sentences.wordsToUse(topicId: topicId, cardIds: cardIds);
      if (isClosed) return;
      words.isEmpty ? emit(const UseWordState(status: UseWordStatus.empty)) : await _open(words, 0, 0);
    } catch (e, stackTrace) {
      if (isClosed) return;
      addError(e, stackTrace);
      emit(const UseWordState(status: UseWordStatus.error));
    }
  }

  Future<void> _open(List<StudyWord> words, int index, int savedCount) async {
    _edits++;
    emit(UseWordState(status: UseWordStatus.writing, words: words, index: index, savedCount: savedCount));
    final word = words[index];
    try {
      final examples = await _dictionary.examples(word.word, meaning: word.meaning);
      // Người dùng có thể đã sang từ khác trong lúc tra
      if (isClosed || !identical(state.words, words) || state.index != index) return;
      final own = WordForms(word.word).find(word.example);
      emit(state.copyWith(examples: [
        ...examples,
        if (examples.isEmpty && own != null) ExampleSentence(text: word.example, start: own.start, end: own.end),
      ]));
    } catch (e, stackTrace) {
      if (!isClosed) addError(e, stackTrace);
    }
  }

  Future<void> edit(String text) async {
    if (state.status != UseWordStatus.writing) return;
    final edit = ++_edits;
    emit(state.copyWith(check: SentenceCheck.of(text, WordForms(state.word.word)), saveFailed: false));
    // Chữ đang gõ dở luôn "sai chính tả", chờ dừng tay rồi mới soát
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (isClosed || edit != _edits) return;
    final unknown = <String>[];
    try {
      for (final w in SentenceCheck.wordsToSpell(text)) {
        if (WordForms(state.word.word).find(w) == null && await _dictionary.lookUp(w) == null) unknown.add(w);
      }
    } catch (e, stackTrace) {
      if (!isClosed) addError(e, stackTrace);
      return;
    }
    if (isClosed || edit != _edits) return;
    emit(state.copyWith(unknownWords: unknown));
  }

  Future<void> save(String text) async {
    final sentence = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (state.status != UseWordStatus.writing || state.isSaving) return;
    if (!SentenceCheck.of(sentence, WordForms(state.word.word)).canSave) return;
    emit(state.copyWith(isSaving: true, saveFailed: false));
    try {
      await _sentences.add(cardId: state.word.id, text: sentence);
      if (isClosed) return;
      emit(state.copyWith(
        status: UseWordStatus.saved,
        savedText: sentence,
        savedCount: state.savedCount + 1,
        isSaving: false,
      ));
    } catch (e, stackTrace) {
      if (isClosed) return;
      addError(e, stackTrace);
      emit(state.copyWith(isSaving: false, saveFailed: true));
    }
  }

  /// Sang từ kế tiếp, dù đã viết hay bỏ qua.
  Future<void> next() async {
    if (state.status != UseWordStatus.writing && state.status != UseWordStatus.saved) return;
    if (state.isSaving) return;
    if (state.isLast) {
      _edits++;
      emit(state.copyWith(status: UseWordStatus.finished));
    } else {
      await _open(state.words, state.index + 1, state.savedCount);
    }
  }
}
