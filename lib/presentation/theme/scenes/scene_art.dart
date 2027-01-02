import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/scenes/lake_night_art.dart';
import 'package:word_mate/presentation/theme/scenes/terrace_art.dart';
import 'package:word_mate/presentation/theme/scenes/river_night_art.dart';
import 'package:word_mate/presentation/theme/scenes/old_town_art.dart';
import 'package:word_mate/presentation/theme/scenes/bay_art.dart';

/// Cảnh minh hoạ vẽ trong khung [width] x [height], nơi dùng tự co giãn.
abstract class SceneArt {
  static const width = 375.0;
  static const height = 300.0;

  /// Số khóm lúa, thuyền, đèn lồng hoặc hoa đăng nhiều nhất vẽ được trong cảnh.
  static const maxSlots = 12;

  const SceneArt();

  static SceneArt? of(AppStyle style) => switch (style) {
        AppStyle.classic => null,
        AppStyle.terrace => const TerraceArt(),
        AppStyle.bay => const BayArt(),
        AppStyle.oldTown => const OldTownArt(),
        AppStyle.riverNight => const RiverNightArt(),
      };

  /// Tranh trên thẻ từ. Giao diện mặc định không có cảnh ở trang chủ nhưng thẻ
  /// vẫn có tranh.
  static SceneArt onCard(AppStyle style) => of(style) ?? const LakeNightArt();

  /// Cảnh có năm lớp, từ xa tới gần: [paintFar], [paintMotion], [paintNear],
  /// [paintOver] và [paintFront]. Hai lớp có chuyển động nhận [t] chạy từ 0 tới 1
  /// rồi lặp lại, nên mọi chuyển động phải khớp hai đầu. Ba lớp kia đứng yên, chỉ
  /// vẽ một lần. Các lớp trôi lệch nhau nên phải vẽ dư ra ngoài khung một chút.
  void paintFar(Canvas canvas);
  void paintMotion(Canvas canvas, double t);
  void paintNear(Canvas canvas);

  /// Tiền cảnh nhoè sát ống kính.
  void paintFront(Canvas canvas);

  /// Lớp động ở gần, gồm cả vật thể nở theo số từ. [slots] là số vật thể ứng với
  /// mục tiêu ngày, [bloom] là số đã nở, phần lẻ là vật thể đang nở dở.
  void paintOver(Canvas canvas, double t, int slots, double bloom);

  /// Chỗ của vật thể thứ [i], để làm hiệu ứng khi nó vừa nở.
  Offset spot(int i);

  /// Hiệu ứng khi chạm vào cảnh ở [at], [age] chạy từ 0 tới 1 một lần.
  void paintTouch(Canvas canvas, Offset at, double age);

  /// Vẽ trọn cảnh một lần, dùng cho ảnh tĩnh.
  void paintAll(Canvas canvas, double t, int slots, double bloom) {
    paintFar(canvas);
    paintMotion(canvas, t);
    paintNear(canvas);
    paintOver(canvas, t, slots, bloom);
    paintFront(canvas);
  }

  /// Độ nở của vật thể thứ [i].
  static double openness(int i, double bloom) => (bloom - i).clamp(0.0, 1.0);

  /// Nở quá đà một chút rồi thu về, cho cảm giác bung ra.
  static double pop(double open) => open + 0.3 * open * sin(pi * open);
}

/// Quầng sáng mờ dần ra ngoài.
void drawGlow(Canvas canvas, Offset at, double radius, int color, double alpha) {
  if (alpha <= 0 || radius <= 0) return;
  final c = Color(color);
  canvas.drawCircle(
    at,
    radius,
    Paint()..shader = Gradient.radial(at, radius, [c.withValues(alpha: min(1, alpha)), c.withValues(alpha: 0)]),
  );
}

/// Các mảnh bắn ra quanh [at] rồi rơi nhẹ, dùng cho hiệu ứng chạm.
void drawBurst(
  Canvas canvas,
  Offset at,
  double age, {
  required int count,
  required double reach,
  required double fall,
  required void Function(Canvas canvas, int i, double fade) piece,
}) {
  final fade = age < 0.6 ? 1.0 : (1 - age) / 0.4;
  final glide = 1 - exp(-4 * age);
  for (var i = 0; i < count; i++) {
    final a = 2 * pi * i / count + at.dx;
    final d = reach * (0.6 + 0.4 * sin(i * 2.4 + at.dy).abs()) * glide;
    canvas
      ..save()
      ..translate(at.dx + cos(a) * d, at.dy + sin(a) * d * 0.8 + fall * age * age)
      ..rotate(a + age * 5);
    piece(canvas, i, fade);
    canvas.restore();
  }
}

/// Khung cảnh kèm phần dư quanh mép.
const scenePage = Rect.fromLTWH(-20, -20, SceneArt.width + 40, SceneArt.height + 40);

Paint fillPaint(int color, [double alpha = 1]) => Paint()..color = Color(color).withValues(alpha: alpha);

Paint strokePaint(int color, double width, [double alpha = 1]) => Paint()
  ..color = Color(color).withValues(alpha: alpha)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

Paint verticalGradient(Rect rect, List<int> colors) => Paint()
  ..shader = Gradient.linear(
    rect.topCenter,
    rect.bottomCenter,
    [for (final c in colors) Color(c)],
    [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
  );

/// Hoa nhiều cánh nhìn thẳng.
void drawBlossom(
  Canvas canvas,
  Offset center,
  double radius,
  int petals,
  Paint petal,
  Paint heart, {
  double turn = 0,
  double slim = 0.34,
}) {
  for (var i = 0; i < petals; i++) {
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..rotate(turn + 2 * pi * i / petals)
      ..drawOval(
        Rect.fromCenter(
          center: Offset(0, -radius * 0.58),
          width: radius * 2 * slim,
          height: radius * 0.95,
        ),
        petal,
      )
      ..restore();
  }
  canvas.drawCircle(center, radius * 0.24, heart);
}
