import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/core/data_state.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/services/word_details.dart';
import 'package:word_mate/domain/usecases/add_card_usecase.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_event.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_state.dart';

class AddWordBloc extends Bloc<AddWordEvent, AddWordState> {
  final AddCardUseCase _addCardUseCase;
  final CardRepository _cardRepository;
  final DictionaryRepository _dictionary;

  static const lookupDelay = Duration(milliseconds: 250);
  Timer? _lookupTimer;

  AddWordBloc(this._addCardUseCase, this._cardRepository, this._dictionary)
      : super(const AddWordState()) {
    on<LoadTopicsEvent>(_onLoadTopics);
    on<UpdateWordEvent>(_onUpdateWord);
    on<UpdateMeaningEvent>(_onUpdateMeaning);
    on<SelectWordTypeEvent>(_onSelectWordType);
    on<SelectTopicEvent>(_onSelectTopic);
    on<AddNewTopicEvent>(_onAddNewTopic);
    on<LookupWordEvent>(_onLookupWord);
    on<SubmitWordEvent>(_onSubmitWord);
  }

  @override
  Future<void> close() {
    _lookupTimer?.cancel();
    return super.close();
  }

  /// Từ điển lỗi thì vẫn thêm được từ, chỉ thiếu phiên âm và ví dụ.
  Future<WordDetails?> _lookUp(String word) async {
    try {
      return await _dictionary.lookUp(word);
    } catch (e, stackTrace) {
      addError(e, stackTrace);
      return null;
    }
  }

  Future<void> _onLoadTopics(
      LoadTopicsEvent event, Emitter<AddWordState> emit) async {
    emit(state.copyWith(status: AddWordStatus.loading));
    try {
      final topics = await _cardRepository.getTopics();
      emit(state.copyWith(
        status: AddWordStatus.initial,
        topics: topics,
        selectedTopicId: event.preSelectedTopicId,
      ));
    } catch (_) {
      emit(state.copyWith(status: AddWordStatus.initial));
    }
  }

  void _onUpdateWord(UpdateWordEvent event, Emitter<AddWordState> emit) {
    final changed = event.word.trim() != state.word.trim();
    emit(state.copyWith(
      word: event.word,
      status: state.statusAfterEdit,
      lookupStatus: changed ? LookupStatus.none : null,
    ));
    if (!changed) return;
    _lookupTimer?.cancel();
    if (event.word.trim().length < 2) return;
    _lookupTimer = Timer(lookupDelay, () => add(LookupWordEvent()));
  }

  Future<void> _onLookupWord(LookupWordEvent event, Emitter<AddWordState> emit) async {
    final word = state.word.trim();
    final details = await _lookUp(word);
    // Người dùng đã gõ tiếp hoặc đóng sheet: kết quả này không còn đúng.
    if (emit.isDone || state.word.trim() != word) return;
    emit(state.copyWith(
      lookupStatus: details == null ? LookupStatus.notFound : LookupStatus.found,
      details: details,
    ));
  }

  void _onUpdateMeaning(UpdateMeaningEvent event, Emitter<AddWordState> emit) {
    emit(state.copyWith(meaning: event.meaning, status: state.statusAfterEdit));
  }

  void _onSelectWordType(
      SelectWordTypeEvent event, Emitter<AddWordState> emit) {
    // Toggle off if same type is selected again
    if (state.selectedType == event.type) {
      emit(state.copyWith(clearType: true, status: state.statusAfterEdit));
    } else {
      emit(state.copyWith(selectedType: event.type, status: state.statusAfterEdit));
    }
  }

  void _onSelectTopic(SelectTopicEvent event, Emitter<AddWordState> emit) {
    // Toggle off if same topic is selected again
    if (state.selectedTopicId == event.topicId) {
      emit(state.copyWith(clearTopicId: true));
    } else {
      emit(state.copyWith(selectedTopicId: event.topicId));
    }
  }

  Future<void> _onAddNewTopic(
      AddNewTopicEvent event, Emitter<AddWordState> emit) async {
    if (event.name.trim().isEmpty) return;
    try {
      // Trùng tên thì chọn luôn chủ đề đã có
      final topicId = await _cardRepository.findTopicId(event.name) ??
          await _cardRepository.addTopic(name: event.name.trim());
      final topics = await _cardRepository.getTopics();
      emit(state.copyWith(topics: topics, selectedTopicId: topicId));
    } catch (_) {
      // Silently fail - topics list unchanged
    }
  }

  Future<void> _onSubmitWord(
      SubmitWordEvent event, Emitter<AddWordState> emit) async {
    if (!state.isValid) return;

    final word = state.word.trim();
    _lookupTimer?.cancel();
    emit(state.copyWith(status: AddWordStatus.submitting));

    try {
      if (await _cardRepository.cardExists(word: word, type: state.selectedType)) {
        emit(state.copyWith(status: AddWordStatus.duplicate));
        return;
      }
    } catch (_) {
      emit(state.copyWith(status: AddWordStatus.failure));
      return;
    }

    final details = await _lookUp(word) ?? const WordDetails();

    try {
      final result = await _addCardUseCase(AddCardParams(
        word: word,
        meaning: state.meaning.trim(),
        type: state.selectedType,
        topicId: state.selectedTopicId == -1 ? null : state.selectedTopicId,
        ipa: details.ipa,
        example: details.exampleFor(state.selectedType),
      ));

      if (result is DataSuccess && event.addAnother) {
        // Thường nhập nhiều từ cùng chủ đề nên giữ lại chủ đề đã chọn
        emit(AddWordState(
          topics: state.topics,
          selectedTopicId: state.selectedTopicId,
          savedWords: [...state.savedWords, word],
        ));
      } else if (result is DataSuccess) {
        emit(state.copyWith(status: AddWordStatus.success));
      } else {
        emit(state.copyWith(status: AddWordStatus.failure));
      }
    } catch (_) {
      emit(state.copyWith(status: AddWordStatus.failure));
    }
  }
}
