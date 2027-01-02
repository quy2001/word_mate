import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/theme/scenes/scene_fx.dart';

/// Buổi tối: thả hoa đăng trên sông, mỗi từ đã học thắp sáng một ngọn.
/// Trăng sáng ở bên phải.
class RiverNightArt extends SceneArt {
  const RiverNightArt();

  static const _moon = Offset(280, 76);
  static const _bank = 168.0;

  /// Chỗ của hoa đăng và độ lớn, càng gần càng to.
  static const _spots = [
    (Offset(188, 212), 1.0), (Offset(108, 220), 1.05), (Offset(262, 222), 1.05), (Offset(146, 192), 0.72), (Offset(232, 190), 0.7),
    (Offset(60, 200), 0.8), (Offset(316, 204), 0.84), (Offset(150, 244), 1.25), (Offset(226, 248), 1.28), (Offset(70, 248), 1.25),
    (Offset(304, 246), 1.25), (Offset(20, 226), 1.05),
  ];
  static const _petals = [0xFFFF7FA8, 0xFFFFB957, 0xFFFF6F5E, 0xFFC98BFF];
  static final _water = Water(top: _bank, far: 0xFF5A4C98, near: 0xFF0C0B26, sky: 0xFF7D74D6, lightX: 280, light: 0xFFFFF3CF, spread: 40, opacity: 0.66);

  @override
  Offset spot(int i) => _spots[i].$1 - Offset(0, 10 * _spots[i].$2);

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(const Rect.fromLTWH(0, -20, 375, _bank + 20), const [0xFF050718, 0xFF141642, 0xFF3B2F74, 0xFF7A5596]));
    final random = Random(29);
    // Dải ngân hà mờ
    for (var i = 0; i < 12; i++) {
      drawGlow(canvas, Offset(-10 + i * 24.0, 118 - i * 11.0), 34 + random.nextDouble() * 20, i.isEven ? 0xFF6A5BD0 : 0xFF3F7AC4, 0.16);
    }
    for (var i = 0; i < 230; i++) {
      final band = i.isEven;
      final along = random.nextDouble(), off = (random.nextDouble() + random.nextDouble() - 1) * 40;
      final p = band ? Offset(-10 + along * 270 + off * 0.4, 118 - along * 124 + off) : Offset(random.nextDouble() * 400 - 10, random.nextDouble() * 150 - 10);
      canvas.drawCircle(p, 0.25 + random.nextDouble() * 0.5, fillPaint(0xFFFFFFFF, 0.25 + random.nextDouble() * 0.45));
    }
    drawGlow(canvas, _moon, 150, 0xFFB9A8F0, 0.4);
    drawGlow(canvas, _moon, 78, 0xFFFFF0C4, 0.6);

    // Trăng có khối: sáng từ trên trái, miệng hố lõm
    const r = 29.0;
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: _moon, radius: r)));
    drawMesh(
      canvas,
      left: _moon.dx - r,
      right: _moon.dx + r,
      top: (_) => _moon.dy - r,
      bottom: (_) => _moon.dy + r,
      cell: 1,
      rows: 58,
      color: (x, y, v) {
        final dx = (x - _moon.dx) / r, dy = (y - _moon.dy) / r;
        final edge = min(1.0, dx * dx + dy * dy);
        final sea = smooth(0.5, 0.64, fbm(dx * 1.15 + 4, dy * 1.15 + 9));
        final light = 1.02 - 0.42 * edge * edge - 0.14 * (dx + dy) + 0.1 * relief(x / 9, y / 9);
        return mix(0xFF8D80A8, mix(0xFFFFF9E4, 0xFFCDBB9E, sea), light);
      },
    );
    canvas.restore();
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;

    final random = Random(11);
    for (var i = 0; i < 40; i++) {
      final p = Offset(random.nextDouble() * 375, random.nextDouble() * 140);
      final r = 0.6 + random.nextDouble() * 0.9;
      final speed = 5 + random.nextInt(9), phase = random.nextDouble();
      if ((p - _moon).distance < 38) continue;
      final shine = 0.5 + 0.5 * sin(2 * pi * (t * speed + phase));
      canvas.drawCircle(p, r, fillPaint(0xFFFFFFFF, 0.3 + 0.7 * shine));
      if (i % 6 == 0) {
        drawGlow(canvas, p, 8 * shine, 0xFFCFD8FF, 0.6 * shine);
        canvas.drawPath(starPath(p, 2 + 3.5 * shine), fillPaint(0xFFFFFFFF, 0.85 * shine));
      }
    }
    for (final (start, y, w, a, shape) in const [(0.3, 96.0, 104.0, 0.6, 0), (0.85, 54.0, 84.0, 0.5, 1)]) {
      drawPuffCloud(canvas, Offset(((start + t) % 1) * 535 - 80, y), w, a, lit: 0xFFBDB2F0, dark: 0xFF3A3272, shape: shape);
    }

    // Đèn trời bay lên, nhỏ dần
    for (var i = 0; i < 10; i++) {
      final p = (t * (1 + i % 2) + i * 0.149) % 1;
      final size = (1 - 0.62 * p) * (0.8 + 0.14 * (i % 4));
      final at = Offset(24 + (i * 53) % 326 + 12 * sin(wave * 2 + i), 176 - 190 * p);
      final alpha = min(1.0, p * 8) * min(1.0, (1 - p) * 4);
      final fire = 0.9 + 0.1 * sin(wave * 21 + i * 2);
      drawGlow(canvas, at, 23 * size * fire, 0xFFFF9A3D, 0.7 * alpha);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(0.1 * sin(wave * 4 + i))
        ..scale(size);
      if (alpha < 1) canvas.saveLayer(const Rect.fromLTWH(-9, -13, 18, 24), Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
      Sprites.draw(canvas, 'skyLamp', (canvas) {
        final paper = Path()
          ..moveTo(-4.4, 7)
          ..cubicTo(-6, 1, -7.5, -4, -5.6, -8)
          ..quadraticBezierTo(0, -13, 5.6, -8)
          ..cubicTo(7.5, -4, 6, 1, 4.4, 7)
          ..close();
        canvas
          ..drawPath(paper, Paint()..shader = Gradient.radial(const Offset(0, 6), 18, const [Color(0xFFFFF8D0), Color(0xFFFFB34D), Color(0xFFD8502A)], const [0, 0.45, 1]))
          ..drawPath(paper, sideGradient(-7, 7, const [0x4D5A1408, 0x00000000, 0x4D5A1408]))
          ..drawOval(const Rect.fromLTWH(-4.4, 5.8, 8.8, 2.4), fillPaint(0xFF7A2C12))
          ..drawOval(const Rect.fromLTWH(-2, 5, 4, 2.6), fillPaint(0xFFFFFDE6));
      });
      if (alpha < 1) canvas.restore();
      canvas.restore();
    }
  }

  @override
  void paintNear(Canvas canvas) {
    _farBank(canvas);
    // Bờ bên kia soi bóng xuống sông, mặt nước động vẽ đè lên sau
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(-20, _bank, 415, 160))
      ..drawRect(const Rect.fromLTWH(-20, _bank, 415, 160), verticalGradient(const Rect.fromLTWH(0, _bank, 375, 130), const [0xFF4A3D84, 0xFF0B0A22]))
      ..translate(0, _bank)
      ..scale(1, -0.8)
      ..translate(0, -_bank);
    _farBank(canvas);
    canvas.restore();
  }

  void _farBank(Canvas canvas) {
    for (final (rise, shift, lit, shade) in const [(24.0, 1.0, 0xFF8B7BC4, 0xFF2F2860), (11.0, 4.0, 0xFF5B559C, 0xFF14122F)]) {
      double edge(double x) => _bank - rise * (0.45 + 0.55 * fbm(x / 46 + shift, shift)) - 5 * (fbm(x / 7, shift + 2) - 0.3);
      drawMesh(
        canvas,
        left: -20,
        right: 395,
        top: edge,
        bottom: (_) => _bank + 1,
        cell: 2,
        rows: 14,
        color: (x, y, v) => mix(shade, lit, 0.3 + 0.5 * relief(x / 16 + shift, y / 14) + 0.35 * exp(-pow((x - _moon.dx) / 110, 2)) - 0.3 * v),
      );
    }
    // Hàng cây ven sông, phía trăng sáng hơn
    for (var i = 0; i < 30; i++) {
      final x = -14 + i * 13.6 + 5 * sin(i * 2.4);
      final moonlit = exp(-pow((x - _moon.dx) / 120, 2)) * 0.6 + 0.25;
      drawBush(canvas, Offset(x, _bank), 5.5 + 3.5 * sin(i * 1.9).abs(), seed: i, lit: mix(0xFF2B3566, 0xFF9FA8E0, moonlit), base: mix(0xFF1A2048, 0xFF4A5496, moonlit), dark: 0xFF0B0D26);
    }
    _tower(canvas, 62, _bank);
    _bridge(canvas);
  }

  /// Tháp chùa bảy tầng, mặt phải hứng ánh trăng. [x] là giữa chân tháp.
  void _tower(Canvas canvas, double x, double base) {
    drawGlow(canvas, Offset(x, base - 40), 58, 0xFFFFB45A, 0.28);
    canvas.drawRect(Rect.fromLTWH(x - 25, base - 7, 50, 9), sideGradient(x - 25, x + 25, const [0xFF1B1740, 0xFF4B4384, 0xFF7C70B8]));
    for (var i = 0; i < 7; i++) {
      final half = 15.5 - i * 1.6, y = base - 7 - i * 10.5;
      // Thân tháp bát giác: ba mặt sáng tối khác nhau
      for (final (from, to, color) in [(-1.0, -0.45, 0xFF1E1A45), (-0.45, 0.45, 0xFF3B3470), (0.45, 1.0, 0xFF7468B2)]) {
        canvas.drawRect(Rect.fromLTRB(x + half * from, y - 10, x + half * to, y), verticalGradient(Rect.fromLTRB(x - half, y - 10, x + half, y), [mix(color, 0xFF000000, 0.45), color]));
      }
      final door = Rect.fromLTRB(x - 2.5, y - 7, x + 2.5, y);
      drawGlow(canvas, door.center, 11, 0xFFFFB84D, 0.75);
      canvas
        ..drawRRect(RRect.fromRectAndCorners(door, topLeft: const Radius.circular(2.5), topRight: const Radius.circular(2.5)), verticalGradient(door, const [0xFFFFF2BC, 0xFFFFA63D]))
        // Mái cong vênh ở hai góc
        ..drawPath(
          Path()
            ..moveTo(x - half - 6, y - 12)
            ..quadraticBezierTo(x - half, y - 10, x - half + 1.5, y - 14)
            ..lineTo(x + half - 1.5, y - 14)
            ..quadraticBezierTo(x + half, y - 10, x + half + 6, y - 12)
            ..quadraticBezierTo(x, y - 5.6, x - half - 6, y - 12)
            ..close(),
          sideGradient(x - half - 6, x + half + 6, const [0xFF2A2355, 0xFF5A4E96, 0xFFB3A6E6]),
        )
        ..drawPath(
          Path()
            ..moveTo(x - half - 6, y - 12)
            ..quadraticBezierTo(x, y - 5.6, x + half + 6, y - 12),
          strokePaint(0xFFD9CEFF, 0.7, 0.6),
        );
    }
    canvas
      ..drawLine(Offset(x, base - 82), Offset(x, base - 96), sideGradient(x - 1.2, x + 1.2, const [0xFF5A4E96, 0xFFEDE4FF])..strokeWidth = 2.2)
      ..drawCircle(Offset(x, base - 89), 2.2, ballPaint(Offset(x, base - 89), 2.2, 0xFFFFF3CF, 0xFFD9B86A, 0xFF7A5A2C));
  }

  static double _deck(double x) => _bank - 3 - 24 * sin(pi * (x - 130) / 150);

  /// Cầu cong: lan can sau, mặt cầu, sườn cầu rồi lan can trước.
  void _bridge(Canvas canvas) {
    Path along(double lift) {
      final path = Path()..moveTo(130, _deck(130) - lift);
      for (var x = 133.0; x <= 280; x += 3) {
        path.lineTo(x, _deck(x) - lift);
      }
      return path;
    }

    void rail(double lift, int dark, int lit, double width) {
      for (var x = 135.0; x <= 276; x += 7) {
        canvas.drawLine(Offset(x, _deck(x) - lift), Offset(x, _deck(x) - lift - 7.5), strokePaint(mix(dark, lit, 0.45), width));
      }
      canvas
        ..drawPath(along(lift + 7.5), strokePaint(dark, width * 1.9))
        ..drawPath(along(lift + 8), strokePaint(lit, width * 0.8));
    }

    for (final x in const [155.0, 180.0, 205.0, 230.0, 255.0]) {
      for (final (dx, a, b) in const [(3.0, 0xFF2E1028, 0xFF4E1C38), (0.0, 0xFF4A1830, 0xFFB04A55)]) {
        canvas.drawRect(Rect.fromLTRB(x + dx - 1.7, _deck(x), x + dx + 1.7, _bank + 1), sideGradient(x + dx - 1.7, x + dx + 1.7, [a, b]));
      }
    }
    rail(5, 0xFF4E1A30, 0xFF9A4250, 1);
    canvas
      ..drawPath(along(2.5), strokePaint(0xFFC98A6A, 6))
      ..drawPath(along(-1.2), strokePaint(0xFF4E1428, 4.4))
      ..drawPath(along(0.2), strokePaint(0xFFD8525C, 2));
    rail(0, 0xFF7A2036, 0xFFFF8E84, 1.3);
    for (final x in const [142.0, 168.0, 193.0, 218.0, 243.0, 268.0]) {
      final lamp = Offset(x, _deck(x) - 13);
      drawGlow(canvas, lamp, 15, 0xFFFFB84D, 0.85);
      canvas
        ..drawLine(lamp, lamp + const Offset(0, 6), strokePaint(0xFF4E1428, 1.2))
        ..drawCircle(lamp, 2.5, ballPaint(lamp, 2.5, 0xFFFFFFF0, 0xFFFFDB85, 0xFFF08A35, light: Offset.zero));
    }
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;
    _water.paint(canvas, wave);

    // Trăng vỡ vụn trên sóng
    for (var i = 0; i < 26; i++) {
      final depth = (i * 0.618) % 1;
      final shine = sin(wave * (7 + i % 4) + i * 1.8);
      if (shine <= 0) continue;
      final at = Offset(_moon.dx + (0.5 - (i * 0.377) % 1) * (26 + 66 * depth), _bank + 4 + 110 * depth);
      canvas.drawOval(Rect.fromCenter(center: at, width: (7 + 15 * depth) * shine, height: 1.3 + depth), fillPaint(0xFFFFF6D8, 0.85 * shine));
    }
    // Ánh đèn cầu loang
    for (final (i, x) in const [142.0, 168.0, 193.0, 218.0, 243.0, 268.0].indexed) {
      for (var k = 0; k < 4; k++) {
        final w = 3.4 + 1.8 * sin(wave * 8 + i * 1.3 + k * 2);
        canvas.drawOval(Rect.fromCenter(center: Offset(x + 1.5 * sin(wave * 6 + k + i), _bank + 15 + k * 5), width: w * 2, height: 1.8), fillPaint(0xFFFFC76B, 0.5 - k * 0.1));
      }
    }

    final order = [for (var i = 0; i < slots; i++) i]..sort((a, b) => _spots[a].$1.dy.compareTo(_spots[b].$1.dy));
    for (final i in order) {
      final (at, size) = _spots[i];
      final drift = Offset(4.5 * sin(wave * 2 + i * 1.9), 1.3 * sin(wave * 5 + i));
      _lotusLamp(canvas, at + drift, size, SceneArt.openness(i, bloom), 1 + 0.1 * sin(wave * 13 + i * 2.3) + 0.06 * sin(wave * 29 + i), 0.05 * sin(wave * 5 + i * 1.3), i % _petals.length, wave);
    }

    // Đom đóm ven sông
    for (var i = 0; i < 14; i++) {
      final at = Offset((i * 73) % 375 + 18 * sin(wave * (1 + i % 3) + i), 166 + (i * 17) % 70 + 10 * cos(wave * (2 + i % 2) + i * 2));
      final shine = max(0.0, sin(wave * (6 + i % 5) + i * 2.3));
      drawGlow(canvas, at, i % 4 == 0 ? 12 : 8, 0xFFE9FF9B, 0.7 * shine);
      canvas.drawCircle(at, 1.1, fillPaint(0xFFF8FFD6, shine));
    }
  }

  /// Cành liễu rủ và đốm sáng nhoè sát ống kính.
  @override
  void paintFront(Canvas canvas) {
    final random = Random(17);
    for (var i = 0; i < 8; i++) {
      final x = 334.0 + i * 8, h = 40.0 + random.nextDouble() * 62;
      final stem = blurPaint(0xFF0D1230, 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      double bend(double y) => x - 9 * sin(pi * 0.8 * y / h);
      final path = Path()..moveTo(x, -24);
      for (var y = 0.0; y <= h; y += 4) {
        path.lineTo(bend(y), y);
      }
      canvas.drawPath(path, stem);
      for (var y = -4.0; y < h; y += 5) {
        for (final side in const [-1.0, 1.0]) {
          final from = Offset(bend(y), y);
          canvas.drawPath(leafPath(from, from + Offset(side * (4 + random.nextDouble() * 2), 9), 1.7), blurPaint(random.nextInt(3) == 0 ? 0xFF3B4A86 : 0xFF141A40, 0.8));
        }
      }
    }
    for (final (x, y, r, c) in const [(22.0, 292.0, 20.0, 0xFFFFB057), (-2.0, 262.0, 13.0, 0xFFFF7FA8), (356.0, 288.0, 22.0, 0xFFC98BFF), (382.0, 256.0, 14.0, 0xFFFFB057)]) {
      canvas.drawCircle(Offset(x, y), r, blurPaint(c, 4, 0.2));
    }
    drawVignette(canvas, 0xFF02030F, 0.45);
  }

  /// Nước gợn ánh vàng, đốm sáng toả ra.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    drawGlow(canvas, at, 54 * (0.4 + age), 0xFFFFC76B, 0.8 * (1 - age));
    for (final delay in const [0.0, 0.15, 0.3]) {
      final p = (age - delay) / (1 - delay);
      if (p <= 0) continue;
      canvas.drawOval(Rect.fromCenter(center: at, width: 120 * p, height: 48 * p), strokePaint(0xFFFFE3A6, 2, 0.8 * (1 - p)));
    }
    drawBurst(canvas, at, age, count: 16, reach: 50, fall: -18, piece: (canvas, i, fade) {
      drawGlow(canvas, Offset.zero, i.isEven ? 7 : 4, _petals[i % _petals.length], fade);
      canvas.drawCircle(Offset.zero, 1.4, fillPaint(0xFFFFF4CC, fade));
    });
  }

  /// Hoa đăng hình sen. Chưa học thì còn là nụ tối, học rồi thì nở và có nến.
  void _lotusLamp(Canvas canvas, Offset at, double size, double open, double flicker, double tilt, int kind, double wave) {
    final pop = SceneArt.pop(open);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(size);
    drawShadow(canvas, const Offset(0, 5), 44, 11, 0.7, color: 0xFF03030F);
    if (open > 0) {
      // Ánh nến hắt xuống nước, vỡ theo sóng
      canvas
        ..save()
        ..translate(0, 11)
        ..scale(1, 0.5);
      drawGlow(canvas, Offset.zero, 38 * flicker, mix(_petals[kind], 0xFFFFA94D, 0.6), 0.75 * open);
      canvas.restore();
      for (var i = 0; i < 4; i++) {
        final w = (10 - i * 1.8) * (0.8 + 0.25 * sin(wave * 10 + i * 2 + kind));
        canvas.drawOval(Rect.fromCenter(center: Offset(1.5 * sin(wave * 7 + i * 1.7), 9.0 + i * 3.8), width: w * 2, height: 1.9), fillPaint(0xFFFFDD96, (0.75 - i * 0.16) * open));
      }
    }
    canvas.rotate(tilt);
    void body(Canvas canvas) => _lotusBody(canvas, open, kind);
    if (open == 0) {
      Sprites.draw(canvas, 'lotusBud', body);
    } else if (open == 1) {
      Sprites.draw(canvas, ('lotus', kind), body);
    } else {
      body(canvas);
    }
    if (open > 0) {
      final tip = Offset(0.9 * sin(wave * 17 + kind * 2), -19 * pop * flicker);
      drawGlow(canvas, const Offset(0, -11), 34 * flicker, 0xFFFFC76B, 0.6 * open);
      for (final (w, h, color) in const [(3.0, 1.0, 0xFFFF9A2E), (1.7, 0.72, 0xFFFFF7C8)]) {
        canvas.drawPath(
          Path()
            ..moveTo(0, -6)
            ..quadraticBezierTo(-w * pop * 1.5, -9, tip.dx * h, -6 + (tip.dy + 6) * h)
            ..quadraticBezierTo(w * pop * 1.5, -9, 0, -6)
            ..close(),
          fillPaint(color, open),
        );
      }
    }
    canvas.restore();
  }

  void _lotusBody(Canvas canvas, double open, int kind) {
    final pop = SceneArt.pop(open);
    final cloth = mix(0xFF5C5294, _petals[kind], open);
    final deep = mix(mix(cloth, 0xFF0E0828, 0.55), mix(_petals[kind], 0xFF6A1030, 0.45), open);
    final glow = mix(mix(cloth, 0xFFFFFFFF, 0.1), 0xFFFFF6D6, open);
    canvas
      // Lá sen đỡ bên dưới
      ..drawOval(const Rect.fromLTWH(-18, 0, 36, 9), fillPaint(0xFF0B2A28))
      ..drawOval(const Rect.fromLTWH(-18, -1.2, 36, 9), sideGradient(-18, 18, [mix(0xFF17403C, 0xFF2E7A5C, open), mix(0xFF265A54, 0xFF67B07A, open), mix(0xFF17403C, 0xFF2E7A5C, open)]));
    // Ba vòng cánh từ sau ra trước; nụ thì các cánh khép lại
    const rings = [
      (<double>[-0.35, 0.35, 0.0], 17.0, 0.5),
      (<double>[-1.2, 1.2, -0.72, 0.72], 16.5, 0.22),
      (<double>[-1.45, 1.45, -0.95, 0.95, -0.42, 0.42], 11.5, 0.0),
    ];
    for (final (spreads, len, dim) in rings) {
      for (final spread in spreads) {
        final h = len * (0.8 + 0.25 * pop);
        final petal = Path()
          ..moveTo(0, 1)
          ..cubicTo(-h * 0.36, -h * 0.25, -h * 0.3, -h * 0.72, 0, -h)
          ..cubicTo(h * 0.3, -h * 0.72, h * 0.36, -h * 0.25, 0, 1)
          ..close();
        canvas
          ..save()
          ..translate(spread * 2.4 * pop, 4)
          ..rotate(spread * (0.3 + 0.7 * pop))
          ..drawPath(
            petal,
            Paint()
              ..shader = Gradient.linear(Offset.zero, Offset(0, -h), [Color(mix(glow, deep, dim * 0.5)), Color(mix(cloth, deep, dim)), Color(mix(mix(cloth, 0xFFFFFFFF, 0.25), deep, dim))], const [0, 0.55, 1]),
          )
          ..drawPath(petal, sideGradient(-h * 0.3, h * 0.3, [0x00000000, 0x00000000, mix(0x00000000, deep, 0.55)]))
          ..drawPath(petal, strokePaint(mix(cloth, 0xFFFFFFFF, 0.55), 0.5, 0.25 + 0.45 * open))
          ..restore();
      }
    }
  }
}
