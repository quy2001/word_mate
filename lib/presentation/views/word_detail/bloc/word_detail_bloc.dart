import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'word_detail_event.dart';
import 'word_detail_state.dart';

class WordDetailBloc extends Bloc<WordDetailEvent, WordDetailState> {
  final CardRepository _cardRepository;
  final DictionaryRepository _dictionary;

  WordDetailBloc(this._cardRepository, this._dictionary) : super(const WordDetailState()) {
    on<LoadWordDetailEvent>(_onLoadWordDetail);
    on<DeleteWordEvent>(_onDeleteWord);
  }

  Future<void> _onLoadWordDetail(LoadWordDetailEvent event, Emitter<WordDetailState> emit) async {
    if (state.cardData == null) {
      emit(state.copyWith(status: WordDetailStatus.loading));
    }
    try {
      final cardData = await _cardRepository.getCardById(event.cardId);
      if (cardData != null) {
        emit(state.copyWith(status: WordDetailStatus.success, cardData: cardData));
        await _fillMissingDetails(cardData, emit);
      } else {
        emit(state.copyWith(status: WordDetailStatus.failure, errorMessage: 'Card not found'));
      }
    } catch (e) {
      emit(state.copyWith(status: WordDetailStatus.failure, errorMessage: e.toString()));
    }
  }

  /// Từ nhập từ file, hoặc lưu từ trước khi có từ điển trong app, có thể chưa có
  /// phiên âm: tra bổ sung.
  Future<void> _fillMissingDetails(
      Map<String, dynamic> card, Emitter<WordDetailState> emit) async {
    if ((card['ipa'] as String? ?? '').isNotEmpty) return;

    final cardId = card['card_id'] as int;
    final word = card['word'] as String;
    // Không tra được cũng không sao, người dùng vẫn đang xem đúng từ.
    try {
      final details = await _dictionary.lookUp(word);
      if (details == null || details.ipa.isEmpty) return;
      await _cardRepository.fillWordDetails(
        cardId,
        word: word,
        ipa: details.ipa,
        example: details.exampleFor(card['type'] as String?),
      );
      final updated = await _cardRepository.getCardById(cardId);
      if (updated == null || emit.isDone || state.status != WordDetailStatus.success) return;
      emit(state.copyWith(cardData: updated));
    } catch (e, stackTrace) {
      addError(e, stackTrace);
    }
  }

  Future<void> _onDeleteWord(DeleteWordEvent event, Emitter<WordDetailState> emit) async {
    emit(state.copyWith(status: WordDetailStatus.loading));
    try {
      await _cardRepository.deleteCard(event.cardId);
      emit(state.copyWith(status: WordDetailStatus.deleted));
    } catch (e) {
      emit(state.copyWith(status: WordDetailStatus.failure, errorMessage: e.toString()));
    }
  }
}
