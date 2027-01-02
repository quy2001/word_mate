import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/theme/scenes/scene_fx.dart';

/// Buổi trưa: vịnh Hạ Long, mỗi từ đã học là một cánh buồm căng gió.
/// Nắng chiếu từ bên phải.
class BayArt extends SceneArt {
  const BayArt();

  /// Chỗ của thuyền và độ lớn, thuyền gần thì to hơn.
  static const _spots = [
    (Offset(190, 204), 1.0), (Offset(112, 186), 0.78), (Offset(262, 190), 0.82), (Offset(66, 228), 1.1), (Offset(304, 232), 1.12),
    (Offset(152, 166), 0.56), (Offset(226, 164), 0.54), (Offset(140, 246), 1.2), (Offset(230, 250), 1.22), (Offset(90, 162), 0.48),
    (Offset(284, 162), 0.48), (Offset(20, 252), 1.15),
  ];
  static const _sun = Offset(286, 48);
  static const _horizon = 146.0;
  static final _water = Water(top: _horizon, far: 0xFFA9E4DC, near: 0xFF0E6F86, sky: 0xFF8FE6E2, lightX: 286, light: 0xFFFFFCE6, spread: 46);

  @override
  Offset spot(int i) => _spots[i].$1 - Offset(0, 20 * _spots[i].$2);

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(const Rect.fromLTWH(0, -20, 375, _horizon + 20), const [0xFF3E9FDD, 0xFF8ED0EE, 0xFFE4F6F2]));
    drawGlow(canvas, _sun, 170, 0xFFFFF7CF, 0.75);

    // Hai lớp đảo xa chìm trong hơi nước
    for (final (x, w, h, flip) in const [(28.0, 62.0, 52.0, false), (78.0, 44.0, 68.0, true), (126.0, 54.0, 40.0, false), (196.0, 48.0, 54.0, false), (238.0, 62.0, 36.0, true), (296.0, 52.0, 64.0, false), (346.0, 64.0, 48.0, true)]) {
      _karst(canvas, x, _horizon + 1, w, h, haze: 0.72, flip: flip);
    }
    for (final (x, w, h, flip) in const [(104.0, 46.0, 46.0, true), (164.0, 36.0, 60.0, false), (262.0, 48.0, 52.0, false), (222.0, 28.0, 30.0, true)]) {
      _karst(canvas, x, _horizon + 2, w, h, haze: 0.42, flip: flip);
    }
    // Hơi nước sát chân trời
    canvas.drawRect(const Rect.fromLTWH(-20, 118, 415, 32), verticalGradient(const Rect.fromLTWH(0, 118, 375, 32), const [0x00F2FCF8, 0xB3F2FCF8]));
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;
    drawSun(canvas, _sun, 18, wave, core: 0xFFFFFFF2, edge: 0xFFFFE58A, halo: 0xFFFFF6C4, reach: 220);
    for (final (start, y, w, laps, a, shape) in const [(0.08, 76.0, 92.0, 1, 1.0, 0), (0.5, 44.0, 74.0, 1, 0.95, 1), (0.3, 98.0, 46.0, 2, 0.7, 2)]) {
      drawPuffCloud(canvas, Offset(((start + t * laps) % 1) * 535 - 80, y + 1.5 * sin(wave * 2 + y)), w, a, dark: 0xFF9CC3DE, shape: shape);
    }
    _water.paint(canvas, wave);

    // Nắng lấp lánh thành dải dưới mặt trời
    for (var i = 0; i < 34; i++) {
      final glint = sin(wave * (6 + i % 5) + i * 1.9);
      if (glint <= 0) continue;
      final depth = (i * 0.618) % 1;
      final at = Offset(_sun.dx + (0.5 - (i * 0.377) % 1) * (36 + 110 * depth), _horizon + 4 + 120 * depth);
      final w = (2.5 + 8 * depth) * glint;
      canvas.drawOval(Rect.fromCenter(center: at, width: w * 2, height: 1.2 + 1.2 * depth), fillPaint(0xFFFFFFFF, 0.9 * glint));
      if (i % 6 == 0) drawGlow(canvas, at, 9 * glint, 0xFFFFFFFF, 0.7 * glint);
    }
  }

  @override
  void paintNear(Canvas canvas) {
    for (final (x, base, w, h, flip) in const [(58.0, 176.0, 44.0, 52.0, true), (318.0, 178.0, 42.0, 60.0, false), (8.0, 185.0, 96.0, 104.0, false), (368.0, 189.0, 100.0, 114.0, true)]) {
      // Bóng đảo dưới nước
      canvas
        ..save()
        ..translate(x, base)
        ..scale(flip ? -1 : 1, -0.55)
        ..drawPath(_shape(w, h), verticalGradient(Rect.fromLTWH(-w / 2, -h, w, h), const [0x000F5563, 0x1A0F5563, 0x800F5563]))
        ..restore();
      _karst(canvas, x, base, w, h, flip: flip);
    }
    drawVignette(canvas, 0xFF04323F, 0.26);
  }

  static Path _shape(double w, double h) => Path()
    ..moveTo(-0.5 * w, 0)
    ..cubicTo(-0.47 * w, -0.45 * h, -0.43 * w, -0.72 * h, -0.25 * w, -0.88 * h)
    ..cubicTo(-0.12 * w, -1.02 * h, 0.08 * w, -1.04 * h, 0.19 * w, -0.88 * h)
    ..cubicTo(0.33 * w, -0.68 * h, 0.3 * w, -0.52 * h, 0.4 * w, -0.38 * h)
    ..cubicTo(0.48 * w, -0.26 * h, 0.46 * w, -0.1 * h, 0.5 * w, 0)
    ..close();

  /// Đảo đá vôi: vách dựng đứng có nếp nứt, sườn phải hứng nắng, đỉnh phủ cây.
  /// [x] là giữa chân đảo, [haze] là độ chìm trong hơi nước.
  void _karst(Canvas canvas, double x, double base, double w, double h, {double haze = 0, bool flip = false}) {
    const mist = 0xFFCFEAEA;
    final shape = _shape(w, h);
    final sun = flip ? -1.0 : 1.0;
    final seed = x * 0.37;
    final near = haze == 0;
    canvas
      ..save()
      ..translate(x, base)
      ..scale(sun, 1)
      ..save()
      ..clipPath(shape);
    drawMesh(
      canvas,
      left: -w / 2,
      right: w / 2,
      top: (_) => -h * 1.02,
      bottom: (_) => 1,
      cell: near ? 1.3 : 2,
      rows: near ? 64 : 32,
      color: (px, py, v) {
        final round = px / (w * 0.5) * sun;
        final crack = relief(px / 8 + seed, py / 46) * sun;
        final light = 0.46 + 0.34 * round + 1.15 * crack;
        final rock = mix(0xFF3E5358, 0xFFF1E9CF, light);
        final moss = smooth(0.42, 0.6, fbm(px / 9 + seed, py / 12) + 0.42 * (0.62 - v));
        final green = mix(0xFF1F5138, 0xFFA5CC62, light + 0.5 * relief(px / 3 + seed, py / 3) * sun);
        var color = mix(rock, green, moss);
        color = mix(color, 0xFF1C3336, smooth(0.9, 1, v) * 0.85);
        return mix(color, mist, haze + (near ? 0.12 * v : 0.2 * v));
      },
    );
    canvas.restore();
    if (near) {
      // Tán cây nhô lên khỏi đường viền đỉnh đảo
      final random = Random(w.toInt());
      for (var i = 0; i < 110; i++) {
        final a = -0.44 + 0.72 * random.nextDouble();
        final crown = 1 - pow((a + 0.03) / 0.5, 2) * 0.55;
        final p = Offset(a * w, -h * (0.97 * crown - random.nextDouble() * 0.16));
        final r = h * (0.016 + random.nextDouble() * 0.022);
        canvas.drawCircle(p, r, ballPaint(p, r, mix(0xFFC3DE74, 0xFF6FA653, random.nextDouble()), 0xFF4F8F4A, 0xFF265C3B, light: Offset(0.45 * sun, -0.5)));
      }
      canvas.drawOval(Rect.fromLTWH(-w * 0.51, -0.8, w * 1.02, 2.4), fillPaint(0xFFF2FFFB, 0.6));
    }
    canvas.restore();
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;
    final order = [for (var i = 0; i < slots; i++) i]..sort((a, b) => _spots[a].$1.dy.compareTo(_spots[b].$1.dy));
    for (final i in order) {
      final (at, size) = _spots[i];
      final drift = Offset(5 * size * sin(wave + i * 2.1), 1.3 * size * sin(wave * 5 + i));
      _junk(canvas, at + drift, size, SceneArt.openness(i, bloom), wave, i);
    }

    // Hải âu lượn vòng
    for (final (x, y, rx, k) in const [(150.0, 112.0, 70.0, 0.0), (210.0, 96.0, 90.0, 2.4), (110.0, 126.0, 46.0, 4.4)]) {
      final o = Offset(x + rx * sin(wave * 2 + k), y + 11 * sin(wave * 4 + k));
      // Vỗ cánh một đoạn rồi dang cánh lượn
      final flap = 3 + 3.4 * sin(wave * 24 + k) * smooth(-0.2, 0.4, sin(wave * 3 + k));
      canvas
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.16 * cos(wave * 2 + k));
      for (final side in const [-1.0, 1.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(side * 5, -flap - 2.4, side * 12, -flap + 0.5)
            ..quadraticBezierTo(side * 5.5, -flap + 0.8, 0, 2)
            ..close(),
          sideGradient(0, side * 12, const [0xFFFFFFFF, 0xFFF1F6FA, 0xFF6F8794]),
        );
      }
      canvas
        ..drawOval(const Rect.fromLTWH(-1.7, -1.6, 3.4, 5), fillPaint(0xFFFFFFFF))
        ..restore();
    }

    // Cá nhảy khỏi mặt nước, mỗi vòng ba lần
    for (final (start, x, y) in const [(0.2, 182.0, 232.0), (0.52, 274.0, 212.0), (0.85, 100.0, 210.0)]) {
      final p = (t - start) / 0.035;
      if (p <= 0 || p >= 1) continue;
      canvas
        ..save()
        ..translate(x + 30 * p, y - 24 * sin(pi * p))
        ..rotate(-0.9 + 1.8 * p)
        ..drawPath(
          Path()
            ..moveTo(-5, 0)
            ..lineTo(-10.5, -3.6)
            ..lineTo(-10.5, 3.6)
            ..close(),
          fillPaint(0xFF9CC4D2),
        )
        ..drawOval(const Rect.fromLTWH(-6.5, -2.6, 13, 5.2), verticalGradient(const Rect.fromLTWH(-6, -2.6, 12, 5.2), const [0xFF5F9DB4, 0xFFF7FDFF]))
        ..restore();
      _ripple(canvas, Offset(x, y), p, 15, 0.8);
    }
  }

  void _ripple(Canvas canvas, Offset at, double age, double reach, double alpha) {
    for (final delay in const [0.0, 0.18, 0.36]) {
      final p = (age - delay) / (1 - delay);
      if (p <= 0 || p >= 1) continue;
      final r = reach * (1 - pow(1 - p, 2));
      final ring = Rect.fromCenter(center: at, width: r * 2, height: r * 0.8);
      canvas
        ..drawOval(ring.shift(const Offset(0, 1.6)), strokePaint(0xFF0A4B59, 1.8 * (1 - p), 0.4 * alpha * (1 - p)))
        ..drawOval(ring, strokePaint(0xFFFFFFFF, 2 * (1 - p) + 0.4, alpha * (1 - p)));
    }
  }

  /// Nước gợn sóng và bắn giọt.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    _ripple(canvas, at, age, 66, 0.95);
    drawBurst(canvas, at, min(1, age * 1.5), count: 14, reach: 32, fall: 30, piece: (canvas, i, fade) {
      final r = i.isEven ? 2.6 : 1.6;
      canvas
        ..drawCircle(Offset.zero, r, fillPaint(0xFFBFF1F2, 0.9 * fade))
        ..drawCircle(Offset(r * 0.3, -r * 0.3), r * 0.45, fillPaint(0xFFFFFFFF, fade));
    });
  }

  /// Ở sát ống kính: cành cây rủ góc phải, mỏm đá góc trái.
  @override
  void paintFront(Canvas canvas) {
    canvas.drawPath(
      Path()
        ..moveTo(-24, 322)
        ..lineTo(-24, 262)
        ..quadraticBezierTo(8, 258, 22, 282)
        ..quadraticBezierTo(44, 290, 54, 322)
        ..close(),
      blurPaint(0xFF17383B, 2.4),
    );
    canvas.drawPath(
      Path()
        ..moveTo(400, -14)
        ..quadraticBezierTo(366, 6, 336, 10),
      blurPaint(0xFF2E3B22, 1.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4,
    );
    final random = Random(12);
    for (var i = 0; i < 26; i++) {
      final along = random.nextDouble();
      final from = Offset(392 - 62 * along, -8 + 20 * along);
      final a = pi * (0.25 + 0.6 * random.nextDouble());
      canvas.drawPath(
        leafPath(from, from + Offset(cos(a), sin(a)) * (13 + 9 * random.nextDouble()), 4.2),
        blurPaint(const [0xFF2B5A31, 0xFF4B8340, 0xFF79AA4B][i % 3], 1.3),
      );
    }
  }

  /// Thuyền buồm cánh dơi. Chưa học thì buồm còn cuộn, học rồi thì kéo lên.
  void _junk(Canvas canvas, Offset at, double size, double open, double wave, int i) {
    final raised = open > 0 ? max(0.14, SceneArt.pop(open)) : 0.14;
    final cloth = open > 0 ? (i.isEven ? 1 : 2) : 0;
    final way = i % 3 == 1 ? -1.0 : 1.0;
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(size);
    drawShadow(canvas, const Offset(-4, 5), 60, 11, 0.6, color: 0xFF053945);

    // Bóng buồm loang dưới nước, lắc theo sóng
    if (open > 0) {
      canvas
        ..save()
        ..translate(0, 6)
        ..skew(0.25 * sin(wave * 6 + i), 0)
        ..scale(way, -0.42 * raised);
      Sprites.draw(canvas, ('sailMirror', cloth), (canvas) {
        canvas.saveLayer(const Rect.fromLTWH(-30, -50, 60, 60), Paint()..color = const Color(0x52000000));
        _sails(canvas, cloth);
        canvas.restore();
      });
      canvas.restore();
    }
    // Vệt nước sau đuôi thuyền
    for (var k = 0; k < 3; k++) {
      final p = (wave / (2 * pi) * 14 + k / 3 + i * 0.2) % 1;
      canvas.drawLine(Offset(way * (-18 - 15 * p), 5 + p), Offset(way * (-22 - 20 * p), 5 + p), strokePaint(0xFFFFFFFF, 1.3, 0.6 * (1 - p)));
    }

    canvas
      ..rotate(0.04 * sin(wave * 5 + i * 1.3))
      ..scale(way, 1)
      ..drawLine(const Offset(3, -4), const Offset(3, -43), sideGradient(2, 4, const [0xFF3A2416, 0xFF9C6B42])..strokeWidth = 1.7)
      ..drawLine(const Offset(-11, -5), const Offset(-11, -31), sideGradient(-12, -10, const [0xFF3A2416, 0xFF9C6B42])..strokeWidth = 1.4)
      ..save()
      ..translate(0, -6)
      ..skew(0.035 * sin(wave * 4 + i), 0)
      ..scale(1 + 0.05 * sin(wave * 6 + i), raised);
    Sprites.draw(canvas, ('sails', cloth), (canvas) => _sails(canvas, cloth));
    canvas.restore();
    Sprites.draw(canvas, 'hull', _hull);
    // Cờ đuôi nheo
    final flag = 2 * sin(wave * 18 + i);
    canvas
      ..drawPath(
        Path()
          ..moveTo(3, -43)
          ..quadraticBezierTo(7, -43 + flag, 12, -41 - flag * 0.6)
          ..quadraticBezierTo(7, -40 + flag, 3, -39.5)
          ..close(),
        fillPaint(0xFFE23D32),
      )
      ..restore();
  }

  /// Hai cánh buồm, mỗi cánh chia thành các ô vải phồng giữa các nan tre.
  /// Chân buồm ở y = 0.
  void _sails(Canvas canvas, int cloth) {
    final (lit, base, dark) = const [(0xFFF4E8CF, 0xFFCDB796, 0xFF8C7552), (0xFFFF9A5C, 0xFFDB5429, 0xFF8C2415), (0xFFFFD98A, 0xFFF09A35, 0xFFA9551A)][cloth];
    for (final (x, w, h) in const [(-11.0, 12.0, 23.0), (3.0, 20.0, 35.0)]) {
      const panels = 5;
      // Mép trước gần như thẳng, mép sau cong ra
      double back(double v) => x + w * (0.5 + 0.34 * sin(pi * (0.25 + 0.6 * v)) - 0.62 * max(0, v - 0.62));
      double front(double v) => x - w * (0.44 - 0.3 * v * v);
      for (var p = 0; p < panels; p++) {
        final a = p / panels, b = (p + 1) / panels;
        final rect = Rect.fromLTRB(front(a), -h * b, back(a), -h * a);
        final panel = Path()
          ..moveTo(front(a), -h * a)
          ..lineTo(front(b), -h * b - 0.8)
          ..quadraticBezierTo(x + w * 0.2, -h * b - 2, back(b), -h * b + 0.6)
          ..quadraticBezierTo(back((a + b) / 2) + 1.6, -h * (a + b) / 2, back(a), -h * a + 0.6)
          ..quadraticBezierTo(x + w * 0.2, -h * a - 1.2, front(a), -h * a)
          ..close();
        canvas
          ..drawPath(panel, sideGradient(rect.left, rect.right, [dark, base, lit, base]))
          // Vải phồng: sáng ở giữa ô, tối sát nan
          ..drawPath(panel, verticalGradient(rect, const [0x59000000, 0x00000000, 0x33FFFFFF, 0x00000000, 0x40000000]))
          ..drawPath(
            Path()
              ..moveTo(front(a), -h * a)
              ..quadraticBezierTo(x + w * 0.2, -h * a - 1.2, back(a), -h * a + 0.6),
            strokePaint(0xFF5A2413, 0.9),
          );
      }
    }
  }

  void _hull(Canvas canvas) {
    final side = Path()
      ..moveTo(-22, -10)
      ..quadraticBezierTo(-15, -4, -4, -4)
      ..lineTo(14, -5)
      ..lineTo(23, -12)
      ..quadraticBezierTo(21, 3, 12, 5)
      ..lineTo(-12, 5)
      ..quadraticBezierTo(-19, 2, -22, -10)
      ..close();
    canvas
      // Lòng thuyền và mui
      ..drawPath(
        Path()
          ..moveTo(-21, -10)
          ..quadraticBezierTo(0, -8, 22, -12)
          ..lineTo(14, -4)
          ..lineTo(-5, -3)
          ..close(),
        fillPaint(0xFF3B2213),
      )
      ..drawRRect(RRect.fromRectAndCorners(const Rect.fromLTWH(-7, -11, 17, 8), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)),
          verticalGradient(const Rect.fromLTWH(-7, -11, 17, 8), const [0xFFEFC98C, 0xFF8A5C33]))
      ..drawPath(side, verticalGradient(const Rect.fromLTWH(-22, -12, 45, 17), const [0xFFC98B54, 0xFF8A5531, 0xFF3A1F11]))
      ..save()
      ..clipPath(side)
      ..drawRect(const Rect.fromLTWH(-22, -12, 45, 17), sideGradient(-22, 23, const [0x66000000, 0x00000000, 0x40FFE2B0]))
      ..restore();
    for (final y in const [-1.5, 1.5]) {
      canvas.drawLine(Offset(-17, y), Offset(18, y - 0.8), strokePaint(0xFF3A1F11, 0.6, 0.7));
    }
    canvas
      ..drawPath(
        Path()
          ..moveTo(-22, -10)
          ..quadraticBezierTo(-15, -4, -4, -4)
          ..lineTo(14, -5)
          ..lineTo(23, -12),
        strokePaint(0xFFFFDFA6, 1.3),
      )
      ..drawLine(const Offset(-15, 5.4), const Offset(15, 5.4), strokePaint(0xFFFFFFFF, 1.4, 0.8));
  }
}
