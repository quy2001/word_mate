import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/scenes/garden_art.dart';
import 'package:word_mate/presentation/theme/scenes/night_art.dart';
import 'package:word_mate/presentation/theme/scenes/paper_art.dart';
import 'package:word_mate/presentation/theme/scenes/pond_art.dart';

/// Cảnh minh hoạ vẽ trong khung [width] x [height], nơi dùng tự co giãn.
abstract class SceneArt {
  static const width = 375.0;
  static const height = 300.0;

  /// Số hoa, sen, sách hoặc sao nhiều nhất vẽ được trong cảnh.
  static const maxSlots = 12;

  const SceneArt();

  static SceneArt? of(AppStyle style) => switch (style) {
        AppStyle.classic => null,
        AppStyle.garden => const GardenArt(),
        AppStyle.pond => const PondArt(),
        AppStyle.paper => const PaperArt(),
        AppStyle.night => const NightArt(),
      };

  /// Cảnh có bốn lớp, từ xa tới gần: [paintFar], [paintMotion], [paintNear] và
  /// [paintOver]. Lớp xa và gần đứng yên; hai lớp kia nhận [t] chạy từ 0 tới 1
  /// rồi lặp lại, nên mọi chuyển động phải khớp hai đầu.
  void paintFar(Canvas canvas);
  void paintMotion(Canvas canvas, double t);
  void paintNear(Canvas canvas, int slots, double bloom);

  /// Lớp trên cùng, gồm cả vật thể nở theo số từ. [slots] là số vật thể ứng với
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
    paintNear(canvas, slots, bloom);
    paintOver(canvas, t, slots, bloom);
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

const scenePage = Rect.fromLTWH(0, 0, SceneArt.width, SceneArt.height);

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

/// Hoa nhiều cánh nhìn thẳng, dùng cho cả hoa cúc lẫn sen.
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

void drawPine(Canvas canvas, double x, double base, double h, int color) {
  final paint = fillPaint(color);
  for (var i = 0; i < 3; i++) {
    final top = base - h + h * 0.24 * i;
    final half = h * (0.17 + 0.075 * i);
    canvas.drawPath(
      Path()
        ..moveTo(x, top)
        ..lineTo(x + half, top + h * 0.46)
        ..lineTo(x - half, top + h * 0.46)
        ..close(),
      paint,
    );
  }
  canvas.drawRect(Rect.fromLTWH(x - 1.5, base - h * 0.08, 3, h * 0.08), fillPaint(0xFF7A5A44));
}

void drawCloud(Canvas canvas, Offset at, double w, Paint paint) {
  canvas
    ..drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: at, width: w, height: w * 0.22), Radius.circular(w * 0.11)),
      paint,
    )
    ..drawCircle(at + Offset(-w * 0.14, -w * 0.09), w * 0.15, paint)
    ..drawCircle(at + Offset(w * 0.1, -w * 0.12), w * 0.19, paint);
}

/// Ngôi nhà nhỏ, [x] và [base] là góc dưới bên trái.
void drawHouse(Canvas canvas, double x, double base, {required bool night}) {
  canvas
    ..drawRect(Rect.fromLTWH(x + 35, base - 47, 7, 18), fillPaint(night ? 0xFF241F45 : 0xFF8C4A3E))
    ..drawRect(Rect.fromLTWH(x, base - 28, 46, 28), fillPaint(night ? 0xFF332C5C : 0xFFF6EBD3))
    ..drawPath(
      Path()
        ..moveTo(x - 6, base - 27)
        ..lineTo(x + 23, base - 50)
        ..lineTo(x + 52, base - 27)
        ..close(),
      fillPaint(night ? 0xFF282250 : 0xFFB4503F),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x + 7, base - 20, 12, 11), const Radius.circular(1.5)),
      fillPaint(night ? 0xFFFFD98A : 0xFFA9C6D8),
    )
    ..drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x + 28, base - 20, 10, 20), const Radius.circular(1.5)),
      fillPaint(night ? 0xFF1F1A40 : 0xFF7D5640),
    );
}
