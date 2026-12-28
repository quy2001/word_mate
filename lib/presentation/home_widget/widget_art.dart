import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Vẽ sẵn ảnh cho widget ngoài màn hình chính, vì ở đó không chạy được Flutter.
class WidgetArt {
  /// Ảnh ngang cho widget "Hôm nay", ảnh dọc cho widget "Từ của bạn".
  static const wide = Size(560, 340);
  static const tall = Size(380, 460);

  /// Tăng khi hình vẽ thay đổi, để không dùng lại ảnh cũ còn lưu trên máy.
  static const version = 2;

  static Future<Uint8List> render(AppPalette palette, Size size, {required int learned, required int goal}) async {
    final recorder = PictureRecorder();
    paint(Canvas(recorder), palette, size, learned: learned, goal: goal);
    final picture = recorder.endRecording();
    final image = await picture.toImage(size.width.toInt(), size.height.toInt());
    try {
      return (await image.toByteData(format: ImageByteFormat.png))!.buffer.asUint8List();
    } finally {
      image.dispose();
      picture.dispose();
    }
  }

  static void paint(Canvas canvas, AppPalette palette, Size size, {required int learned, required int goal}) {
    final progress = (learned / max(1, goal)).clamp(0.0, 1.0);
    final art = SceneArt.of(palette.style);
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    if (art == null) {
      _paintClassic(canvas, palette, size, progress);
    } else {
      final scale = max(size.width / SceneArt.width, size.height / SceneArt.height);
      final slots = min(max(1, goal), SceneArt.maxSlots);
      canvas
        ..translate((size.width - SceneArt.width * scale) / 2, size.height - SceneArt.height * scale)
        ..scale(scale);
      art.paintAll(canvas, 0.1, slots, progress * slots);
    }
    canvas.restore();
  }

  /// Giao diện gốc không có cảnh nên dùng vòng mục tiêu quen thuộc.
  static void _paintClassic(Canvas canvas, AppPalette palette, Size size, double progress) {
    final colors = palette.background;
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = Gradient.linear(Offset.zero, Offset(0, size.height), colors, const [0, 0.5, 1]),
    );
    final center = size.center(Offset.zero);
    final radius = min(size.width, size.height) * 0.3;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.24
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawCircle(center, radius * 1.45, Paint()..color = palette.accent.withValues(alpha: 0.16))
      ..drawCircle(center, radius, ring..color = palette.ink.withValues(alpha: 0.16));
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2,
        2 * pi * progress,
        false,
        ring..color = palette.goalColors.first,
      );
    }
    // Quyển sách mở ở giữa vòng
    final w = radius * 0.5;
    final page = Paint()..color = palette.ink;
    for (final side in const [-1.0, 1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(center.dx + side * w * 0.08, center.dy - w * 0.5)
          ..quadraticBezierTo(center.dx + side * w * 0.5, center.dy - w * 0.8, center.dx + side * w, center.dy - w * 0.55)
          ..lineTo(center.dx + side * w, center.dy + w * 0.5)
          ..quadraticBezierTo(center.dx + side * w * 0.5, center.dy + w * 0.25, center.dx + side * w * 0.08, center.dy + w * 0.6)
          ..close(),
        page,
      );
    }
  }
}
