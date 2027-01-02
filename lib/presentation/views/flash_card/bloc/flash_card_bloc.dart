import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:word_mate/domain/entities/review_snapshot.dart';
import 'package:word_mate/domain/repositories/card_repository.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';
import 'flash_card_event.dart';
import 'flash_card_state.dart';

class FlashCardBloc extends Bloc<FlashCardEvent, FlashCardState> {
  final CardRepository _cardRepository;

  /// Kết quả ghi của từng lượt vuốt, theo đúng thứ tự, để hoàn tác.
  final List<Future<ReviewSnapshot?>> _reviews = [];

  /// Hàng đợi ghi DB: lượt ôn và hoàn tác luôn chạy tuần tự.
  Future<void> _pendingWrites = Future.value();
  bool _isReviewMode = false;

  FlashCardBloc(this._cardRepository) : super(const FlashCardState()) {
    on<LoadFlashCards>(_onLoadFlashCards);
    on<SwipeCardEvent>(_onSwipeCard);
    on<UndoSwipeEvent>(_onUndoSwipe);
    on<FlipCardEvent>(_onFlipCard);
    on<RestudyUnknownEvent>(_onRestudyUnknown);
  }

  Future<T?> _enqueueWrite<T>(Future<T?> Function() write) {
    final result = _pendingWrites.then((_) => write()).catchError((Object e, StackTrace st) {
      if (!isClosed) addError(e, st);
      return null;
    });
    _pendingWrites = result;
    return result;
  }

  @override
  Future<void> close() async {
    await _pendingWrites;
    return super.close();
  }

  Future<void> _onLoadFlashCards(LoadFlashCards event, Emitter<FlashCardState> emit) async {
    _reviews.clear();
    _isReviewMode = event.isReviewMode;
    emit(state.copyWith(status: FlashCardStatus.loading, remainingDue: 0));
    try {
      final List<Map<String, dynamic>> cards;
      if (event.isReviewMode) {
        cards = await _cardRepository.getDueForReviewCards(extraNew: event.extraNew);
      } else {
        cards = await _cardRepository.getCards(topicId: event.topicId);
      }
      if (cards.isEmpty) {
        emit(state.copyWith(status: FlashCardStatus.finished, cards: [], swipeHistory: []));
      } else {
        emit(state.copyWith(
          status: FlashCardStatus.loaded,
          cards: cards,
          currentIndex: 0,
          isFlipped: false,
          swipeHistory: [],
        ));
      }
    } catch (_) {
      emit(state.copyWith(status: FlashCardStatus.error));
    }
  }

  Future<void> _onSwipeCard(SwipeCardEvent event, Emitter<FlashCardState> emit) async {
    if (state.currentIndex >= state.cards.length) return;

    final cardId = state.cards[state.currentIndex]['card_id'] as int;
    final rating = event.isKnown ? SrsScheduler.ratingKnown : SrsScheduler.ratingUnknown;
    _reviews.add(_enqueueWrite(
      () => _cardRepository.reviewCard(cardId: cardId, rating: rating),
    ));

    final newHistory = List<bool>.from(state.swipeHistory)..add(event.isKnown);
    if (state.currentIndex >= state.cards.length - 1) {
      emit(state.copyWith(
        status: FlashCardStatus.finished,
        currentIndex: state.currentIndex + 1,
        swipeHistory: newHistory,
      ));
      if (_isReviewMode) await _countRemaining(emit);
    } else {
      emit(state.copyWith(
        currentIndex: state.currentIndex + 1,
        isFlipped: false, // Reset flip state for the next card
        swipeHistory: newHistory,
      ));
    }
  }

  Future<void> _countRemaining(Emitter<FlashCardState> emit) async {
    await _pendingWrites;
    try {
      final remaining = await _cardRepository.countDueCards();
      if (emit.isDone || state.status != FlashCardStatus.finished) return;
      emit(state.copyWith(remainingDue: remaining));
    } catch (e, stackTrace) {
      addError(e, stackTrace);
    }
  }

  void _onUndoSwipe(UndoSwipeEvent event, Emitter<FlashCardState> emit) {
    if (state.currentIndex > 0 && _reviews.isNotEmpty) {
      final review = _reviews.removeLast();
      _enqueueWrite<void>(() async {
        final snapshot = await review;
        if (snapshot != null) await _cardRepository.undoReview(snapshot);
      });

      final newHistory = List<bool>.from(state.swipeHistory)..removeLast();
      emit(state.copyWith(
        status: FlashCardStatus.loaded,
        currentIndex: state.currentIndex - 1,
        isFlipped: false,
        swipeHistory: newHistory,
        remainingDue: 0,
      ));
    }
  }

  void _onRestudyUnknown(RestudyUnknownEvent event, Emitter<FlashCardState> emit) {
    if (state.status != FlashCardStatus.finished) return;
    final unknown = [
      for (var i = 0; i < state.swipeHistory.length; i++)
        // Vừa trả lời chưa nhớ nên chuỗi nhớ đúng đã về 0
        if (!state.swipeHistory[i]) {...state.cards[i], 'streak': 0},
    ];
    if (unknown.isEmpty) return;
    _reviews.clear();
    emit(state.copyWith(
      status: FlashCardStatus.loaded,
      cards: unknown,
      currentIndex: 0,
      isFlipped: false,
      swipeHistory: [],
      remainingDue: 0,
    ));
  }

  void _onFlipCard(FlipCardEvent event, Emitter<FlashCardState> emit) {
    emit(state.copyWith(isFlipped: !state.isFlipped));
  }
}
