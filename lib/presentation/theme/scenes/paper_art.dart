import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Buổi chiều: góc đọc sách bên cửa sổ, mỗi từ đã học là một cuốn sách lên kệ.
class PaperArt extends SceneArt {
  const PaperArt();

  static const _covers = [0xFFC9694F, 0xFF55805B, 0xFF7C6399, 0xFFD6A545, 0xFF4B7490, 0xFFA9524B];

  static const _window = Rect.fromLTWH(224, 62, 118, 104);
  static const _leaves = [0xFFD98A3D, 0xFFC05F3A, 0xFFE8B65A];

  @override
  Offset spot(int i) => Offset(50 + (i % 6) * 24.0, (i < 6 ? 162 : 232) - 24);

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(scenePage, const [0xFFE3C6A2, 0xFFF3E0C3, 0xFFE4C59F]));
    drawGlow(canvas, _window.center, 190, 0xFFFFE7B0, 0.7);
    // Hoạ tiết giấy dán tường
    for (var y = 20.0; y < 250; y += 26) {
      for (var x = (y ~/ 26).isEven ? 8.0 : 24.0; x < 375; x += 32) {
        canvas.drawPath(starPath(Offset(x, y), 3), fillPaint(0xFFC79A6C, 0.2));
      }
    }
    canvas
      ..drawRRect(RRect.fromRectAndRadius(_window.inflate(6), const Radius.circular(8)), fillPaint(0xFFA9764E))
      ..drawRect(_window, verticalGradient(_window, const [0xFFF3AE7C, 0xFFFBDFA6, 0xFFF9C489]));
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;
    canvas
      ..save()
      ..clipRect(_window);
    // Hoàng hôn ngoài cửa sổ: nắng thở, mây trôi, chim và lá bay
    const sun = Offset(283, 136);
    drawGlow(canvas, sun, 56 + 5 * sin(wave * 3), 0xFFFFF0BE, 0.95);
    canvas.drawCircle(sun, 19, fillPaint(0xFFF7C552));
    for (final (start, y, w) in const [(0.1, 82.0, 34.0), (0.6, 98.0, 26.0)]) {
      drawCloud(canvas, Offset(204 + ((start + t * 2) % 1) * 160, y), w, fillPaint(0xFFFFF3DC, 0.7));
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(224, 140)
          ..cubicTo(250, 126, 300, 148, 342, 130)
          ..lineTo(342, 170)
          ..lineTo(224, 170)
          ..close(),
        fillPaint(0xFFB79E6C),
      )
      ..drawPath(
        Path()
          ..moveTo(224, 150)
          ..cubicTo(262, 134, 292, 160, 342, 146)
          ..lineTo(342, 170)
          ..lineTo(224, 170)
          ..close(),
        fillPaint(0xFF8A7B54),
      );
    final flight = (t * 3) % 1;
    for (final (dx, dy) in const [(0.0, 0.0), (-9.0, -5.0), (-10.0, 5.0)]) {
      final o = Offset(214 + flight * 150 + dx, 100 - 16 * flight + dy);
      final flap = 2.2 * sin(wave * 50 + dx);
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - 4, o.dy - flap)
          ..lineTo(o.dx, o.dy)
          ..lineTo(o.dx + 4, o.dy - flap),
        strokePaint(0xFF7A5A40, 1.2),
      );
    }
    for (var i = 0; i < 6; i++) {
      final p = (t * (3 + i % 2) + i * 0.19) % 1;
      canvas
        ..save()
        ..translate(232 + (i * 23) % 100 + 12 * sin(wave * 6 + i), 58 + 116 * p)
        ..rotate(wave * 5 + i)
        ..drawPath(petalPath(7), fillPaint(_leaves[i % 3]))
        ..restore();
    }
    canvas.restore();

    // Vệt nắng xiên vào phòng
    canvas.drawPath(
      Path()
        ..moveTo(224, 166)
        ..lineTo(342, 166)
        ..lineTo(250, 300)
        ..lineTo(60, 300)
        ..close(),
      Paint()
        ..shader = Gradient.linear(const Offset(283, 166), const Offset(160, 300), [
          const Color(0xFFFFF1CC).withValues(alpha: 0.6 + 0.12 * sin(wave * 3)),
          const Color(0x22FFF1CC),
        ]),
    );
  }

  @override
  void paintNear(Canvas canvas, int slots, double bloom) {
    canvas
      ..drawRect(Rect.fromLTWH(_window.center.dx - 2, _window.top, 4, _window.height), fillPaint(0xFFA9764E))
      ..drawRect(Rect.fromLTWH(_window.left, _window.center.dy - 2, _window.width, 4), fillPaint(0xFFA9764E))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(212, 170, 142, 9), const Radius.circular(3)), fillPaint(0xFF8B5C39));

    // Chậu cây trên bậu cửa
    for (final (turn, len) in const [(-0.7, 24.0), (-0.25, 30.0), (0.2, 28.0), (0.65, 22.0)]) {
      canvas
        ..save()
        ..translate(328, 156)
        ..rotate(turn)
        ..drawOval(Rect.fromLTWH(-4, -len, 8, len), fillPaint(0xFF6E9562))
        ..restore();
    }
    canvas.drawPath(
      Path()
        ..moveTo(317, 154)
        ..lineTo(339, 154)
        ..lineTo(335, 170)
        ..lineTo(321, 170)
        ..close(),
      fillPaint(0xFFC4704E),
    );

    // Kệ sách
    const shelf = Rect.fromLTWH(24, 100, 172, 146);
    canvas
      ..drawRRect(RRect.fromRectAndRadius(shelf, const Radius.circular(8)), fillPaint(0xFF6E4227))
      ..drawRRect(RRect.fromRectAndRadius(shelf.deflate(8), const Radius.circular(4)), fillPaint(0xFF4F2D1A));
    for (final y in const [162.0, 232.0]) {
      canvas
        ..drawRect(Rect.fromLTWH(30, y, 160, 8), fillPaint(0xFF9A6238))
        ..drawRect(Rect.fromLTWH(30, y, 160, 2), fillPaint(0xFFC08A5B));
    }
    for (var i = 0; i < slots; i++) {
      final row = i ~/ 6, col = i % 6;
      final open = SceneArt.openness(i, bloom);
      final h = 40.0 + (i * 7 % 13);
      final base = row == 0 ? 162.0 : 232.0;
      final rect = Rect.fromLTWH(40 + col * 24.0, base - h, 20, h);
      if (open < 1) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(1), const Radius.circular(3)),
          strokePaint(0xFFE9CFAF, 1.2, 0.35),
        );
      }
      if (open > 0) _book(canvas, rect.translate(0, -18 * (1 - SceneArt.pop(open))), _covers[i % _covers.length], min(1, open * 2));
    }

    // Mặt bàn, sổ và tách trà
    canvas
      ..drawRect(const Rect.fromLTWH(0, 254, 375, 46), verticalGradient(const Rect.fromLTWH(0, 254, 375, 46), const [0xFFC08A5B, 0xFFA06B42]))
      ..drawRect(const Rect.fromLTWH(0, 254, 375, 5), fillPaint(0xFFD09B6B))
      ..drawArc(const Rect.fromLTWH(333, 231, 16, 15), -pi / 2, pi, false, strokePaint(0xFFFFF6E6, 3))
      ..drawRRect(
        RRect.fromRectAndCorners(const Rect.fromLTWH(314, 228, 28, 26), bottomLeft: const Radius.circular(9), bottomRight: const Radius.circular(9)),
        fillPaint(0xFFFFF6E6),
      )
      ..drawRect(const Rect.fromLTWH(314, 236, 28, 4), fillPaint(0xFFC9694F));
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;
    _curtains(canvas, wave);
    _cat(canvas, wave);
    _notebook(canvas, t);

    // Hơi nước từ tách trà
    for (var i = 0; i < 4; i++) {
      final p = (t * 8 + i / 4) % 1;
      final y = 226 - 36 * p;
      final x = 321.0 + i * 4.5 + 4 * sin(2 * pi * p + i);
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 5, y - 6, x, y - 12),
        strokePaint(0xFFFFFFFF, 2.4, 0.6 * sin(pi * p)),
      );
    }
    // Bụi nắng
    for (var i = 0; i < 16; i++) {
      final a = 2 * pi * (t * (1 + i % 2) + i / 16);
      drawGlow(
        canvas,
        Offset(120 + i * 12 + 14 * sin(a), 190 + (i * 23 % 66) + 12 * cos(a)),
        3,
        0xFFFFFFFF,
        0.5 + 0.45 * sin(a * 3),
      );
    }
  }

  void _curtains(Canvas canvas, double wave) {
    for (final side in const [-1.0, 1.0]) {
      final x = side < 0 ? 214.0 : 352.0;
      final puff = 7 + 4 * sin(wave * 4 + side);
      canvas
        ..drawPath(
          Path()
            ..moveTo(x - side * 4, 54)
            ..lineTo(x + side * -24, 54)
            ..cubicTo(x - side * (16 + puff), 90, x - side * 8, 118, x - side * (4 + puff), 168)
            ..lineTo(x + side * 6, 168)
            ..close(),
          fillPaint(0xFFFFF4E0, 0.88),
        )
        ..drawPath(
          Path()
            ..moveTo(x - side * 8, 54)
            ..cubicTo(x - side * (6 + puff * 0.5), 96, x - side * 2, 124, x - side * puff * 0.5, 168),
          strokePaint(0xFFE0C49C, 1.2, 0.8),
        );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(202, 50, 162, 5), const Radius.circular(3)),
      fillPaint(0xFF7A4B2C),
    );
  }

  /// Mèo ngủ trên bậu cửa: bụng phập phồng, đuôi ve vẩy, tai thỉnh thoảng giật.
  void _cat(Canvas canvas, double wave) {
    final fur = fillPaint(0xFF5B4136);
    final breath = 1 + 0.035 * sin(wave * 8);
    final swing = 8 * sin(wave * 6);
    final twitch = max(0.0, sin(wave * 3) - 0.96) * 60;
    canvas
      ..drawPath(
        Path()
          ..moveTo(282, 165)
          ..cubicTo(294, 168, 288, 186, 282 + swing * 0.6, 194 + swing.abs() * 0.2),
        strokePaint(0xFF5B4136, 4.5),
      )
      ..save()
      ..translate(262, 170)
      ..scale(1, breath)
      ..drawOval(const Rect.fromLTWH(-24, -20, 48, 21), fur)
      ..drawOval(const Rect.fromLTWH(-4, -17, 22, 9), fillPaint(0xFF7B5B4B, 0.6))
      ..restore()
      ..drawOval(const Rect.fromLTWH(228, 151, 22, 18), fur);
    for (final (x, lift) in [(231.0, 0.0), (241.0, twitch)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x, 155)
          ..lineTo(x + 2, 146 - lift)
          ..lineTo(x + 7, 153)
          ..close(),
        fur,
      );
    }
    for (final x in const [232.0, 240.0]) {
      canvas.drawArc(Rect.fromLTWH(x, 157, 5, 4), 0, pi, false, strokePaint(0xFFF3DDC2, 1.1));
    }
  }

  /// Quyển sổ mở, cứ một lúc lại lật một trang.
  void _notebook(Canvas canvas, double t) {
    Path page(double lift) => Path()
      ..moveTo(250, 254)
      ..quadraticBezierTo(250 + 22 * cos(lift), 244 - 26 * sin(lift), 250 + 44 * cos(lift), 254 - 30 * sin(lift))
      ..lineTo(250 + 44 * cos(lift), 256 - 30 * sin(lift))
      ..close();
    canvas
      ..drawOval(const Rect.fromLTWH(200, 252, 100, 7), fillPaint(0xFF6E4227, 0.35))
      ..drawPath(page(0.04), fillPaint(0xFFFFF9EC))
      ..drawPath(page(pi - 0.04), fillPaint(0xFFFFF3DE));
    final turn = ((t * 5) % 1 - 0.7) / 0.3;
    if (turn > 0) {
      final p = 0.5 - 0.5 * cos(pi * turn);
      final paper = Color.lerp(const Color(0xFFFFF9EC), const Color(0xFFFFF3DE), p)!;
      canvas.drawPath(page(0.04 + (pi - 0.08) * p), Paint()..color = paper);
    }
    canvas.drawLine(const Offset(250, 254), const Offset(250, 249), strokePaint(0xFFCBB391, 1.2));
  }

  /// Lá thu và bụi vàng tung lên.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    drawGlow(canvas, at, 40 * (0.5 + age), 0xFFFFE9B0, 0.7 * (1 - age));
    drawBurst(canvas, at, age, count: 12, reach: 44, fall: 40, piece: (canvas, i, fade) {
      i % 3 == 0
          ? canvas.drawPath(starPath(Offset.zero, 4), fillPaint(0xFFFFF6D8, fade))
          : canvas.drawPath(petalPath(9), fillPaint(_leaves[i % 3], fade));
    });
  }

  void _book(Canvas canvas, Rect rect, int color, double alpha) {
    canvas
      ..drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), fillPaint(color, alpha))
      ..drawRect(Rect.fromLTWH(rect.left, rect.top + 6, rect.width, 2.5), fillPaint(0xFFFFF2D8, 0.7 * alpha))
      ..drawRect(Rect.fromLTWH(rect.left, rect.bottom - 10, rect.width, 2.5), fillPaint(0xFFFFF2D8, 0.7 * alpha));
  }
}
