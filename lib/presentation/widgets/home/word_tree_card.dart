import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/domain/entities/tree_growth.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';

/// Cây lớn dần theo số lượt ôn.
class WordTreeCard extends StatefulWidget {
  final int totalReviews;
  final int reviewsToday;
  final int dayStreak;

  const WordTreeCard({
    super.key,
    required this.totalReviews,
    required this.reviewsToday,
    required this.dayStreak,
  });

  @override
  State<WordTreeCard> createState() => _WordTreeCardState();
}

class _WordTreeCardState extends State<WordTreeCard> with SingleTickerProviderStateMixin {
  late final _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  void _onTap() {
    if (context.reduceMotion) return;
    HapticFeedback.lightImpact();
    _shake.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final growth = TreeGrowth.fromReviews(widget.totalReviews);
    return HomeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.widgetTree, style: HomeCard.titleStyle(context))),
              Semantics(
                label: l10n.streakDays(widget.dayStreak),
                excludeSemantics: true,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: palette.fill(0.08),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.local_fire_department_outlined, color: palette.navMark, size: 17.sp),
                      SizedBox(width: 4.w),
                      Text(
                        '${widget.dayStreak}',
                        style: TextStyle(color: palette.ink, fontSize: 14.sp, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            l10n.treeLevel(growth.level, growth.xpForNext - growth.xp, growth.level + 1),
            style: HomeCard.noteStyle(context),
          ),
          ExcludeSemantics(
            child: RepaintBoundary(
              child: SizedBox(
                width: double.infinity,
                height: 190.h,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _onTap,
                  child: GrowTo(
                    1,
                    builder: (_, grow) => CustomPaint(
                      painter: WordTreePainter(growth, palette.style, grow: grow, shake: _shake),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(5.r),
            child: GrowTo(
              growth.progress,
              builder: (_, value) => LinearProgressIndicator(
                value: value,
                minHeight: 9.h,
                color: palette.accent,
                backgroundColor: palette.fill(0.12),
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12.w,
            children: [
              Text(l10n.treeXp(growth.xp, growth.xpForNext), style: HomeCard.noteStyle(context)),
              Text(
                widget.reviewsToday > 0
                    ? l10n.treeToday(widget.reviewsToday * TreeGrowth.xpPerReview)
                    : l10n.treeHint,
                style: HomeCard.noteStyle(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Cành mọc đệ quy: cấp càng cao càng nhiều tầng cành, trong cấp thì lá dày dần.
class WordTreePainter extends CustomPainter {
  final TreeGrowth growth;
  final AppStyle style;

  /// Phần cây đã mọc, từ gốc lên ngọn.
  final double grow;

  /// Lần rung cây khi chạm, chạy từ 0 tới 1.
  final Animation<double>? shake;

  const WordTreePainter(this.growth, this.style, {this.grow = 1, this.shake}) : super(repaint: shake);

  List<Color> get _leaves => switch (style) {
        AppStyle.terrace => const [Color(0xFF5C9A5E), Color(0xFFF0B93C), Color(0xFF7FB86F), Color(0xFFFFE28A)],
        AppStyle.bay => const [Color(0xFF3F9E96), Color(0xFFE9933A), Color(0xFF6BAE86), Color(0xFFF4C58A)],
        AppStyle.oldTown => const [Color(0xFFD98A3D), Color(0xFFC05F3A), Color(0xFFE8B65A), Color(0xFF8E8A4C)],
        AppStyle.riverNight => const [Color(0xFF8F88F0), Color(0xFFC3B7FF), Color(0xFF5FA8B8), Color(0xFFF3DCA0)],
        AppStyle.classic => const [Color(0xFF9D63FF), Color(0xFFD7B8FF), Color(0xFF2FBFB4), Color(0xFFFF9FC0)],
      };

  @override
  void paint(Canvas canvas, Size size) {
    final ground = Offset(size.width / 2, size.height - 14);
    canvas
      ..drawOval(
        Rect.fromCenter(center: ground + const Offset(0, 5), width: size.width * 0.72, height: 18),
        Paint()..color = const Color(0xFF7FAE72).withValues(alpha: 0.35),
      )
      ..drawOval(
        Rect.fromCenter(center: ground + const Offset(0, 3), width: size.width * 0.5, height: 12),
        Paint()..color = const Color(0xFF6A9F62),
      );
    final depth = min(7, 2 + growth.level ~/ 1.5);
    final leafSize = 9.0 - depth * 0.55;
    // Mỗi tầng cành ngắn đi còn khoảng 0.8, nên chia ngược lại để cả cây cao đúng
    // phần khung mong muốn: cấp thấp hơn nửa khung, cấp cao gần đầy khung.
    final layers = (1 - pow(0.8, depth + 1)) / 0.2;
    final trunk = size.height * (0.52 + 0.05 * depth) / layers;
    final density = 0.45 + 0.55 * growth.progress;
    final random = Random(21);
    final bark = Paint()
      ..color = style == AppStyle.riverNight || style == AppStyle.classic
          ? const Color(0xFF9B7B78)
          : const Color(0xFF7C5440)
      ..strokeCap = StrokeCap.round;
    final leaves = <(Offset, double, Color)>[];

    final shaking = shake?.value ?? 0;
    final sway = 0.035 * sin(shaking * 7 * pi) * (1 - shaking);
    // Mỗi tầng cành mọc sau tầng dưới nó, lá ra cuối cùng
    double grown(int layer) => (grow * (depth + 2) - layer).clamp(0.0, 1.0);
    final leafGrown = grown(depth + 1);

    void branch(Offset from, double angle, double length, int left) {
      final part = grown(depth - left);
      final lean = angle + sway * (depth - left);
      final to = from + Offset(sin(lean), -cos(lean)) * length * part;
      if (part > 0) canvas.drawLine(from, to, bark..strokeWidth = 1.2 + left * left * 0.26);
      if (left <= 2) {
        for (var i = 0; i < 4; i++) {
          final show = random.nextDouble() < density;
          final at = to + Offset(random.nextDouble() - 0.5, random.nextDouble() - 0.5) * leafSize * 3;
          final color = _leaves[random.nextInt(_leaves.length)];
          final turn = random.nextDouble() * pi;
          if (show && leafGrown > 0) leaves.add((at, turn, color));
        }
      }
      if (left == 0) return;
      final spread = 0.34 + random.nextDouble() * 0.16;
      branch(to, angle - spread, length * (0.76 + random.nextDouble() * 0.08), left - 1);
      branch(to, angle + spread, length * (0.76 + random.nextDouble() * 0.08), left - 1);
    }

    branch(ground, 0, trunk, depth);
    for (final (at, turn, color) in leaves) {
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(turn)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: leafSize * 1.5 * leafGrown, height: leafSize * leafGrown),
          Paint()..color = color,
        )
        ..restore();
    }
    if (shaking > 0 && shaking < 1 && leaves.isNotEmpty) _fall(canvas, ground, leaves, leafSize, shaking);
  }

  /// Vài chiếc lá rời cành, chao qua chao lại rồi chạm đất.
  void _fall(Canvas canvas, Offset ground, List<(Offset, double, Color)> leaves, double size, double t) {
    for (var i = 0; i < 12; i++) {
      final (from, turn, color) = leaves[(i * 37) % leaves.length];
      final p = ((t - i * 0.02) / 0.78).clamp(0.0, 1.0);
      if (p == 0) continue;
      canvas
        ..save()
        ..translate(from.dx + 14 * sin(p * 7 + i), from.dy + (ground.dy - from.dy) * p * p)
        ..rotate(turn + p * 5)
        ..drawOval(
          Rect.fromCenter(center: Offset.zero, width: size * 1.5, height: size),
          Paint()..color = color.withValues(alpha: min(1, (1 - t) * 4)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(WordTreePainter old) =>
      old.grow != grow ||
      old.style != style || old.growth.level != growth.level || old.growth.xp != growth.xp;
}
