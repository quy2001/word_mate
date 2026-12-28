import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/entities/study_word.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/services/answer_check.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';
import 'package:word_mate/domain/services/word_forms.dart';

enum PracticeStatus { loading, empty, active, finished, error }

class PracticeState extends Equatable {
  final PracticeStatus status;
  final List<Exercise> exercises;
  final int index;

  /// Câu trả lời đã chấm, null khi chưa trả lời.
  final String? given;
  final bool isCorrect;

  /// Số lần gõ gần đúng ở câu này, để nhắc xem lại chính tả.
  final int closeTries;

  /// Từ đã hỏi tới, và những từ có lần trả lời sai.
  final List<StudyWord> words;
  final Set<int> missed;

  const PracticeState({
    this.status = PracticeStatus.loading,
    this.exercises = const [],
    this.index = 0,
    this.given,
    this.isCorrect = false,
    this.closeTries = 0,
    this.words = const [],
    this.missed = const {},
  });

  Exercise get current => exercises[index];
  bool get isAnswered => given != null;

  PracticeState copyWith({
    PracticeStatus? status,
    List<Exercise>? exercises,
    int? index,
    String? Function()? given,
    bool? isCorrect,
    int? closeTries,
    Set<int>? missed,
  }) =>
      PracticeState(
        status: status ?? this.status,
        exercises: exercises ?? this.exercises,
        index: index ?? this.index,
        given: given == null ? this.given : given(),
        isCorrect: isCorrect ?? this.isCorrect,
        closeTries: closeTries ?? this.closeTries,
        words: words,
        missed: missed ?? this.missed,
      );

  @override
  List<Object?> get props => [status, exercises, index, given, isCorrect, closeTries, words, missed];
}

/// Một phiên bài tập. Mỗi từ được ghi vào lịch ôn một lần: sai ở câu nào thì ghi
/// "chưa nhớ" ngay, đúng hết các câu của từ đó mới ghi là nhớ.
class PracticeCubit extends Cubit<PracticeState> {
  final CardRepository _cards;
  final DictionaryRepository _dictionary;
  final ExerciseBuilder _builder;

  Future<void> _pendingWrites = Future.value();
  final Set<int> _recorded = {};

  PracticeCubit(this._cards, this._dictionary, [ExerciseBuilder? builder])
      : _builder = builder ?? ExerciseBuilder(),
        super(const PracticeState());

  Future<void> load({int? topicId, List<int>? cardIds}) async {
    await _pendingWrites; // lịch ôn của phiên trước phải ghi xong đã
    if (isClosed) return;
    emit(const PracticeState());
    _recorded.clear();
    try {
      final rows = await _cards.getPracticeCards(
        topicId: topicId,
        cardIds: cardIds,
        limit: ExerciseBuilder.maxWords,
      );
      final words = [for (final row in rows) StudyWord.fromCard(row)];
      if (isClosed) return;
      if (words.isEmpty) {
        emit(const PracticeState(status: PracticeStatus.empty));
        return;
      }
      final pool = [for (final row in await _cards.getCards()) StudyWord.fromCard(row)];
      final examples = {for (final w in words) w.id: await _examplesOf(w)};
      if (isClosed) return;
      emit(PracticeState(
        status: PracticeStatus.active,
        words: words,
        exercises: _builder.build(words: words, pool: pool, examples: examples),
      ));
    } catch (e, stackTrace) {
      if (isClosed) return;
      addError(e, stackTrace);
      emit(const PracticeState(status: PracticeStatus.error));
    }
  }

  /// Câu có bản dịch trước, rồi tới câu ví dụ người dùng đã lưu cùng từ.
  Future<List<ExampleSentence>> _examplesOf(StudyWord word) async {
    final own = [
      for (final line in word.example.split('\n'))
        if (WordForms(word.word).find(line.trim()) case final at?)
          ExampleSentence(text: line.trim(), start: at.start, end: at.end),
    ];
    try {
      return [...await _dictionary.examples(word.word, meaning: word.meaning, limit: 12), ...own];
    } catch (e, stackTrace) {
      // Không có câu mẫu thì vẫn còn các kiểu bài khác
      addError(e, stackTrace);
      return own;
    }
  }

  void answer(String given) {
    if (state.status != PracticeStatus.active || state.isAnswered) return;
    final exercise = state.current;
    final result = exercise.kind.isTyped
        ? AnswerCheck.check(given, exercise.answer)
        : (given == exercise.answer ? AnswerResult.correct : AnswerResult.wrong);
    // Gõ nhầm một chữ thì cho xem lại một lần, lần sau mới tính sai
    if (result == AnswerResult.close && state.closeTries == 0) {
      emit(state.copyWith(closeTries: 1));
      return;
    }
    _finish(given, isCorrect: result == AnswerResult.correct);
  }

  /// "Không nhớ": xem đáp án luôn.
  void giveUp() {
    if (state.status == PracticeStatus.active && !state.isAnswered) _finish('', isCorrect: false);
  }

  void _finish(String given, {required bool isCorrect}) {
    final exercise = state.current;
    final id = exercise.word.id;
    final counts = exercise.kind.testsMemory;
    final isRepeat = state.exercises.take(state.index).any((e) => e.word.id == id && e.kind == exercise.kind);
    emit(state.copyWith(
      given: () => given,
      isCorrect: isCorrect,
      missed: isCorrect || !counts ? null : {...state.missed, id},
      // Câu sai được hỏi lại một lần ở cuối phiên, sai nữa thì thôi để phiên có điểm dừng
      exercises: isCorrect || isRepeat ? null : [...state.exercises, _builder.reshuffle(exercise)],
    ));
    if (!counts) return;
    if (!isCorrect) {
      _record(id, SrsScheduler.ratingUnknown);
    } else {
      final hasMore =
          state.exercises.skip(state.index + 1).any((e) => e.word.id == id && e.kind.testsMemory);
      if (!hasMore) {
        _record(id, exercise.kind.isTyped ? SrsScheduler.ratingKnown : SrsScheduler.ratingRecognized);
      }
    }
  }

  void _record(int cardId, int rating) {
    if (!_recorded.add(cardId)) return;
    _pendingWrites = _pendingWrites.then((_) => _cards.reviewCard(cardId: cardId, rating: rating)).then<void>(
      (_) {},
      onError: (Object e, StackTrace st) {
        if (!isClosed) addError(e, st);
      },
    );
  }

  /// Không nghe được lúc này: đổi sang nhìn nghĩa rồi viết từ.
  void skipListening() {
    if (state.status != PracticeStatus.active || state.isAnswered) return;
    if (state.current.kind != ExerciseKind.listen) return;
    emit(state.copyWith(
      closeTries: 0,
      exercises: [
        for (final (i, e) in state.exercises.indexed)
          i >= state.index && e.kind == ExerciseKind.listen
              ? Exercise(kind: ExerciseKind.typeWord, word: e.word, answer: e.answer)
              : e,
      ],
    ));
  }

  void next() {
    if (state.status != PracticeStatus.active) return;
    if (!state.isAnswered && state.current.kind != ExerciseKind.introduce) return;
    if (state.index + 1 < state.exercises.length) {
      emit(state.copyWith(index: state.index + 1, given: () => null, isCorrect: false, closeTries: 0));
    } else {
      emit(state.copyWith(status: PracticeStatus.finished));
    }
  }

  @override
  Future<void> close() async {
    await _pendingWrites;
    return super.close();
  }
}
