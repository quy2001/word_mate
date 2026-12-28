import 'package:equatable/equatable.dart';

abstract class FlashCardEvent extends Equatable {}

class LoadFlashCards extends FlashCardEvent {
  final int? topicId;
  final bool isReviewMode;

  /// Số từ mới muốn học thêm ngoài giới hạn hôm nay.
  final int extraNew;
  LoadFlashCards({this.topicId, this.isReviewMode = false, this.extraNew = 0});
  @override
  List<Object?> get props => [topicId, isReviewMode, extraNew];
}

class SwipeCardEvent extends FlashCardEvent {
  final bool isKnown;
  SwipeCardEvent({required this.isKnown});
  @override
  List<Object?> get props => [isKnown];
}

class UndoSwipeEvent extends FlashCardEvent {
  @override
  List<Object?> get props => [];
}

/// Học lại những từ vừa đánh dấu "chưa nhớ" trong phiên này
class RestudyUnknownEvent extends FlashCardEvent {
  @override
  List<Object?> get props => [];
}

class FlipCardEvent extends FlashCardEvent {
  @override
  List<Object?> get props => [];
}
