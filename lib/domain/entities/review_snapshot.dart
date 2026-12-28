/// Trạng thái của thẻ ngay trước một lượt ôn, dùng để hoàn tác lượt ôn đó.
class ReviewSnapshot {
  final int reviewId;
  final int cardId;
  final int streak;
  final int intervalDays;
  final double easinessFactor;
  final int nextReviewTs;

  const ReviewSnapshot({
    required this.reviewId,
    required this.cardId,
    required this.streak,
    required this.intervalDays,
    required this.easinessFactor,
    required this.nextReviewTs,
  });
}
