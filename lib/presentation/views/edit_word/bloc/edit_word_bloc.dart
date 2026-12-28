import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/core/data_state.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/usecases/update_card_usecase.dart';
import 'edit_word_event.dart';
import 'edit_word_state.dart';

class EditWordBloc extends Bloc<EditWordEvent, EditWordState> {
  final UpdateCardUseCase _updateCardUseCase;
  final CardRepository _cardRepository;
  final DictionaryRepository _dictionary;

  EditWordBloc(
    this._updateCardUseCase,
    this._cardRepository,
    this._dictionary,
  ) : super(const EditWordState()) {
    on<InitEditWordEvent>(_onInit);
    on<UpdateEditWordTextEvent>(_onUpdateWord);
    on<UpdateEditMeaningTextEvent>(_onUpdateMeaning);
    on<UpdateEditExampleEvent>(_onUpdateExample);
    on<SelectEditWordTypeEvent>(_onSelectType);
    on<SelectEditTopicEvent>(_onSelectTopic);
    on<SubmitEditWordEvent>(_onSubmit);
  }

  Future<void> _onInit(InitEditWordEvent event, Emitter<EditWordState> emit) async {
    final card = event.cardData;
    final int selectedTopicId = (card['topic_id'] as int?) ?? -1;

    // Immediately emit initial card data so state is valid and ready
    emit(state.copyWith(
      status: EditWordStatus.initial,
      cardId: (card['card_id'] as int?) ?? 0,
      word: (card['word'] as String?) ?? '',
      originalWord: (card['word'] as String?) ?? '',
      originalType: card['type'] as String?,
      meaning: (card['meaning'] as String?) ?? '',
      selectedType: card['type'] as String?,
      selectedTopicId: selectedTopicId,
      ipa: card['ipa'] as String?,
      audioPath: card['audio_path'] as String?,
      example: card['example'] as String?,
      originalExample: card['example'] as String? ?? '',
    ));

    try {
      final topics = await _cardRepository.getTopics();
      emit(state.copyWith(topics: topics));
    } catch (_) {
    }
  }

  void _onUpdateWord(UpdateEditWordTextEvent event, Emitter<EditWordState> emit) {
    emit(state.copyWith(word: event.word, status: state.statusAfterEdit));
  }

  void _onUpdateMeaning(UpdateEditMeaningTextEvent event, Emitter<EditWordState> emit) {
    emit(state.copyWith(meaning: event.meaning, status: state.statusAfterEdit));
  }

  void _onUpdateExample(UpdateEditExampleEvent event, Emitter<EditWordState> emit) {
    emit(state.copyWith(example: event.example, status: state.statusAfterEdit));
  }

  void _onSelectType(SelectEditWordTypeEvent event, Emitter<EditWordState> emit) {
    if (state.selectedType?.toLowerCase() == event.type.toLowerCase()) {
      emit(state.copyWith(clearType: true, status: state.statusAfterEdit));
    } else {
      emit(state.copyWith(selectedType: event.type.toLowerCase(), status: state.statusAfterEdit));
    }
  }

  void _onSelectTopic(SelectEditTopicEvent event, Emitter<EditWordState> emit) {
    if (state.selectedTopicId == event.topicId) {
      emit(state.copyWith(clearTopicId: true));
    } else {
      emit(state.copyWith(selectedTopicId: event.topicId));
    }
  }

  Future<void> _onSubmit(SubmitEditWordEvent event, Emitter<EditWordState> emit) async {
    if (!state.isValid) return;

    emit(state.copyWith(status: EditWordStatus.submitting));

    final word = state.word.trim();
    final wordChanged = word.toLowerCase() != state.originalWord.trim().toLowerCase();
    final typeChanged =
        (state.selectedType ?? '').toLowerCase() != (state.originalType ?? '').toLowerCase();

    if (wordChanged || typeChanged) {
      try {
        final exists = await _cardRepository.cardExists(
          word: word,
          type: state.selectedType,
          excludeCardId: state.cardId,
        );
        if (exists) {
          emit(state.copyWith(status: EditWordStatus.duplicate));
          return;
        }
      } catch (_) {
        emit(state.copyWith(status: EditWordStatus.failure));
        return;
      }
    }

    // Đổi sang từ khác thì phiên âm, âm thanh và ví dụ cũ không còn đúng,
    // trừ ví dụ người dùng vừa tự viết lại.
    String ipa = wordChanged ? '' : (state.ipa ?? '');
    final audioPath = wordChanged ? '' : (state.audioPath ?? '');
    final typedExample = (state.example ?? '').trim();
    final exampleEdited = typedExample != state.originalExample.trim();
    String example = wordChanged && !exampleEdited ? '' : typedExample;

    if (ipa.isEmpty) {
      try {
        final details = await _dictionary.lookUp(word);
        ipa = details?.ipa ?? '';
        if (example.isEmpty && !exampleEdited) example = details?.exampleFor(state.selectedType) ?? '';
      } catch (e, stackTrace) {
        addError(e, stackTrace); // vẫn lưu, chỉ thiếu phiên âm và ví dụ
      }
    }

    final result = await _updateCardUseCase(UpdateCardParams(
      cardId: state.cardId,
      word: word,
      meaning: state.meaning.trim(),
      type: state.selectedType,
      topicId: state.selectedTopicId == -1 ? null : state.selectedTopicId,
      ipa: ipa,
      audioPath: audioPath,
      example: example,
    ));

    if (result is DataSuccess) {
      emit(state.copyWith(status: EditWordStatus.success));
    } else {
      emit(state.copyWith(status: EditWordStatus.failure));
    }
  }
}
