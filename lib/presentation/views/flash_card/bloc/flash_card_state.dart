import 'package:equatable/equatable.dart';

enum FlashCardStatus { initial, loading, loaded, finished, error }

class FlashCardState extends Equatable {
  final FlashCardStatus status;
  final List<Map<String, dynamic>> cards;
  final int currentIndex;
  final bool isFlipped;
  final List<bool> swipeHistory;

  /// Số từ vẫn cần ôn sau khi xong phiên này (mỗi phiên có giới hạn số từ).
  final int remainingDue;

  const FlashCardState({
    this.status = FlashCardStatus.initial,
    this.cards = const [],
    this.currentIndex = 0,
    this.isFlipped = false,
    this.swipeHistory = const [],
    this.remainingDue = 0,
  });

  FlashCardState copyWith({
    FlashCardStatus? status,
    List<Map<String, dynamic>>? cards,
    int? currentIndex,
    bool? isFlipped,
    List<bool>? swipeHistory,
    int? remainingDue,
  }) {
    return FlashCardState(
      status: status ?? this.status,
      cards: cards ?? this.cards,
      currentIndex: currentIndex ?? this.currentIndex,
      isFlipped: isFlipped ?? this.isFlipped,
      swipeHistory: swipeHistory ?? this.swipeHistory,
      remainingDue: remainingDue ?? this.remainingDue,
    );
  }

  @override
  List<Object?> get props => [status, cards, currentIndex, isFlipped, swipeHistory, remainingDue];
}
