/// Cây từ vựng lớn lên theo số lượt ôn: mỗi lượt được [xpPerReview] XP,
/// cấp n cần n × 100 XP để lên cấp n + 1.
class TreeGrowth {
  static const xpPerReview = 10;

  final int level;

  /// XP đã có trong cấp hiện tại.
  final int xp;

  const TreeGrowth._(this.level, this.xp);

  factory TreeGrowth.fromReviews(int reviews) {
    var level = 1;
    var xp = reviews * xpPerReview;
    while (xp >= level * 100) {
      xp -= level * 100;
      level++;
    }
    return TreeGrowth._(level, xp);
  }

  int get xpForNext => level * 100;
  double get progress => xp / xpForNext;
}
