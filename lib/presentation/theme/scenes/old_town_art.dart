import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/theme/scenes/scene_fx.dart';

/// Buổi chiều: phố cổ Hội An bên sông, mỗi từ đã học thắp một chiếc đèn lồng.
/// Nắng xiên từ bên trái.
class OldTownArt extends SceneArt {
  const OldTownArt();

  /// Ba dây đèn: điểm đầu, điểm cuối và độ võng.
  static const _strings = [
    (Offset(-20, 95), Offset(395, 104), 22.0),
    (Offset(-20, 138), Offset(395, 128), 24.0),
    (Offset(-20, 168), Offset(395, 172), 18.0),
  ];

  /// Đèn thứ i ở dây nào, tại phần nào của dây.
  static const _slots = [
    (0, 0.5), (1, 0.34), (1, 0.66), (0, 0.24), (0, 0.76), (2, 0.5), (2, 0.2), (2, 0.8), (1, 0.12), (1, 0.89), (0, 0.09), (0, 0.92),
  ];
  static const _silks = [0xFFE8362B, 0xFFF59A23, 0xFF9A46C8, 0xFF1FA48F, 0xFFEE4F8C, 0xFFF6C21F];
  static const _sun = Offset(120, 104);
  static const _river = 232.0;
  static final _water = Water(top: _river, far: 0xFFE8A45E, near: 0xFF2E2C52, sky: 0xFFFFC98A, lightX: 120, light: 0xFFFFF0B8, spread: 60, opacity: 0.62);

  /// Nhà: trái, rộng, đỉnh tường, màu tường, màu cửa chớp.
  static const _houses = [
    (-26.0, 92.0, 130.0, 0xFFF4BC4A, 0xFF2F7466), (66.0, 72.0, 150.0, 0xFFF9D070, 0xFF6B3F26), (138.0, 88.0, 126.0, 0xFFF0AE38, 0xFF28687A),
    (226.0, 70.0, 148.0, 0xFFFAD684, 0xFF6B3F26), (296.0, 102.0, 132.0, 0xFFF3B846, 0xFF2F7466),
  ];

  static Offset _onString(int line, double part) {
    final (from, to, sag) = _strings[line];
    return Offset.lerp(from, to, part)! + Offset(0, sag * 4 * part * (1 - part));
  }

  static Offset _hook(int i) => _onString(_slots[i].$1, _slots[i].$2);

  @override
  Offset spot(int i) => _hook(i) + const Offset(0, 16);

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(const Rect.fromLTWH(0, -20, 375, 190), const [0xFF4E4A8C, 0xFFB9688F, 0xFFF28F68, 0xFFFFD58A]));
    drawGlow(canvas, _sun, 210, 0xFFFFDF98, 0.9);
    // Mây dải mỏng hắt nắng
    final random = Random(8);
    for (var i = 0; i < 16; i++) {
      final w = 50 + random.nextDouble() * 90;
      canvas
        ..save()
        ..translate(random.nextDouble() * 375, 12 + i * 5.5)
        ..scale(1, 0.07);
      drawGlow(canvas, Offset.zero, w, i.isEven ? 0xFFFFC7A0 : 0xFFD8739A, 0.6);
      canvas.restore();
    }
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;
    drawSun(canvas, _sun, 21, wave, core: 0xFFFFF6CF, edge: 0xFFFFAE58, halo: 0xFFFFD081);
    for (final (start, y, w, laps, a, shape) in const [(0.1, 60.0, 104.0, 1, 0.75, 0), (0.6, 34.0, 82.0, 1, 0.7, 1), (0.4, 84.0, 54.0, 2, 0.6, 2)]) {
      drawPuffCloud(canvas, Offset(((start + t * laps) % 1) * 535 - 80, y), w, a, lit: 0xFFFFE3C2, dark: 0xFFB8608C, shape: shape);
    }
    // Đàn chim về tổ
    final flight = (t * 2 + 0.4) % 1;
    for (final (dx, dy, k) in const [(0.0, 0.0, 0.0), (13.0, -6.0, 0.8), (14.0, 7.0, 1.5), (27.0, -12.0, 2.2), (28.0, 13.0, 3.0)]) {
      final o = Offset(430 - flight * 500 + dx, 88 - 22 * sin(pi * flight) + dy);
      final flap = 3.6 * sin(wave * 40 + k);
      canvas.drawPath(
        Path()
          ..moveTo(o.dx - 7, o.dy - flap)
          ..quadraticBezierTo(o.dx - 2.5, o.dy - flap * 0.6 - 2, o.dx, o.dy - 0.6)
          ..quadraticBezierTo(o.dx + 2.5, o.dy - flap * 0.6 - 2, o.dx + 7, o.dy - flap)
          ..quadraticBezierTo(o.dx + 2, o.dy, o.dx, o.dy + 1.6)
          ..quadraticBezierTo(o.dx - 2, o.dy, o.dx - 7, o.dy - flap)
          ..close(),
        fillPaint(0xFF47294A, 0.9),
      );
    }
  }

  @override
  void paintNear(Canvas canvas) {
    _street(canvas);
    // Phố soi bóng xuống sông, mặt nước động vẽ đè lên sau
    canvas
      ..save()
      ..clipRect(const Rect.fromLTWH(-20, _river, 415, 90))
      ..drawRect(const Rect.fromLTWH(-20, _river, 415, 90), verticalGradient(const Rect.fromLTWH(0, _river, 375, 70), const [0xFFF5A56C, 0xFFB96A86, 0xFF5A4684]))
      ..translate(0, _river)
      ..scale(1, -0.62)
      ..translate(0, -_river);
    _street(canvas);
    canvas
      ..restore()
      // Mép kè đá
      ..drawRect(const Rect.fromLTWH(-20, 222, 415, 7), verticalGradient(const Rect.fromLTWH(0, 222, 375, 7), const [0xFFF0CFA0, 0xFFB58B66]))
      ..drawRect(const Rect.fromLTWH(-20, 229, 415, 5), verticalGradient(const Rect.fromLTWH(0, 229, 375, 5), const [0xFF6E4E40, 0xFF2E1E22]));
    for (var x = -18.0; x < 395; x += 13) {
      canvas.drawLine(Offset(x, 223), Offset(x - 2, 229), strokePaint(0xFF8A654A, 0.7, 0.7));
    }
  }

  void _street(Canvas canvas) {
    for (final (x, w, top, wall, shutter) in _houses) {
      _house(canvas, x, w, top, wall, shutter);
    }
    // Giàn hoa giấy, bông ngoài sáng bông trong tối
    final random = Random(3);
    for (final (x, y, w, h) in const [(64.0, 156.0, 32.0, 38.0), (224.0, 154.0, 28.0, 42.0), (368.0, 148.0, 34.0, 48.0)]) {
      for (var i = 0; i < 120; i++) {
        final down = random.nextDouble(), side = random.nextDouble() - 0.5;
        final p = Offset(x + side * w * (1.15 - down * 0.65), y + h * down * (1 - side.abs() * 0.5));
        final r = 1.5 + random.nextDouble() * 1.9;
        final front = i / 120;
        final petal = const [0xFF4E8A3C, 0xFFE43F86, 0xFFF76FAE, 0xFFD12C74][i % 4];
        canvas.drawCircle(p, r, fillPaint(mix(mix(petal, 0xFF3A1030, 0.6), mix(petal, 0xFFFFE6D0, 0.22 - side * 0.3), front)));
      }
    }
  }

  void _house(Canvas canvas, double x, double w, double top, int wall, int shutter) {
    const base = 224.0;
    final isTall = top < 140;

    // Tường vữa: loang lổ, tối dưới mái hiên, ấm lên gần cửa
    drawMesh(
      canvas,
      left: x,
      right: x + w,
      top: (_) => top,
      bottom: (_) => base,
      cell: 2.5,
      rows: 40,
      color: (px, py, v) {
        final age = fbm(px / 11 + x, py / 9) - 0.5;
        final eave = exp(-(py - top) / 6) + (isTall && py > top + 52 ? exp(-(py - top - 52) / 6) : 0);
        final side = smooth(0, 5, px - x) * smooth(0, 7, x + w - px);
        final light = 0.62 + 0.55 * age - 0.55 * eave + 0.22 * (1 - (px - _sun.dx).abs() / 260);
        return mix(mix(0xFF8A4A1E, wall, light * (0.55 + 0.45 * side)), 0xFFFFC46A, 0.3 * smooth(0.55, 1, v) * (1 - eave.clamp(0, 1)));
      },
    );

    void window(double wx, double wy, double ww, double wh) {
      final glass = Rect.fromLTWH(wx, wy, ww, wh);
      drawGlow(canvas, glass.center, ww * 1.1, 0xFFFFC45E, 0.45);
      canvas
        ..drawRect(glass.inflate(2).shift(const Offset(1, 1.4)), fillPaint(0xFF3A1D10, 0.55))
        ..drawRect(glass.inflate(1.6), fillPaint(0xFF5A3421))
        ..drawRect(glass, verticalGradient(glass, const [0xFFFFF4C2, 0xFFFFB64E]))
        ..drawLine(Offset(wx + ww / 2, wy), Offset(wx + ww / 2, wy + wh), strokePaint(0xFF5A3421, 0.8));
      // Cửa chớp mở ra hai bên, có khe chớp
      for (final sx in [wx - ww * 0.05, wx + ww * 0.75]) {
        final panel = Rect.fromLTWH(sx, wy - 0.6, ww * 0.3, wh + 1.2);
        canvas.drawRect(panel, sideGradient(panel.left, panel.right, [mix(shutter, 0xFFFFFFFF, 0.35), shutter, mix(shutter, 0xFF000000, 0.45)]));
        for (var y = wy + 1.6; y < wy + wh - 1; y += 2.2) {
          canvas.drawLine(Offset(panel.left + 0.8, y), Offset(panel.right - 0.8, y), strokePaint(mix(shutter, 0xFF000000, 0.5), 0.6));
        }
      }
    }

    void roof(double y, double rise, double over) {
      final shape = Path()
        ..moveTo(x - over, y)
        ..quadraticBezierTo(x + 5, y - rise * 0.35, x + 9, y - rise)
        ..lineTo(x + w - 9, y - rise)
        ..quadraticBezierTo(x + w - 5, y - rise * 0.35, x + w + over, y)
        ..close();
      final area = Rect.fromLTWH(x - over, y - rise, w + over * 2, rise);
      canvas
        ..drawPath(shape.shift(const Offset(2, 4)), fillPaint(0xFF2E140C, 0.4))
        // Ngói âm dương: mỗi hàng ngói là một ống tròn
        ..drawPath(
          shape,
          Paint()
            ..shader = Gradient.linear(
              Offset(x, 0),
              Offset(x + 4.6, rise * 0.1),
              const [Color(0xFF4F2117), Color(0xFFE08A62), Color(0xFFB5573C), Color(0xFF4F2117)],
              const [0, 0.35, 0.65, 1],
              TileMode.repeated,
            ),
        )
        ..save()
        ..clipPath(shape);
      for (var ty = y - rise + 3; ty < y; ty += 3.2) {
        canvas.drawLine(Offset(x - over, ty), Offset(x + w + over, ty), strokePaint(0xFF3E1810, 0.7, 0.55));
      }
      canvas
        ..drawRect(area, verticalGradient(area, const [0x73200C18, 0x00000000, 0x40FFD9A0]))
        ..restore()
        ..drawLine(Offset(x + 7, y - rise), Offset(x + w - 7, y - rise), strokePaint(0xFF5A281B, 3.4))
        ..drawLine(Offset(x + 7, y - rise - 1), Offset(x + w - 7, y - rise - 1), strokePaint(0xFFEAA27C, 1.1))
        ..drawLine(Offset(x - over, y + 0.4), Offset(x + w + over, y + 0.4), strokePaint(0xFFF0B083, 1.3));
    }

    if (isTall) {
      window(x + w * 0.2, top + 12, w * 0.22, 18);
      window(x + w * 0.58, top + 12, w * 0.22, 18);
      // Ban công nhô ra, đổ bóng xuống tường
      canvas
        ..drawRect(Rect.fromLTWH(x + 5, top + 41, w - 8, 5), fillPaint(0xFF3A1D10, 0.45))
        ..drawRect(Rect.fromLTWH(x + 3, top + 38, w - 6, 3), verticalGradient(Rect.fromLTWH(x, top + 38, w, 3), const [0xFFB87B4C, 0xFF4A2818]));
      for (var bx = x + 6; bx < x + w - 4; bx += 4.5) {
        canvas.drawRect(Rect.fromLTWH(bx - 0.8, top + 31, 1.7, 8), sideGradient(bx - 0.8, bx + 0.9, const [0xFFB87B4C, 0xFF4A2818]));
      }
      canvas.drawRect(Rect.fromLTWH(x + 3, top + 29.5, w - 6, 2.2), verticalGradient(Rect.fromLTWH(x, top + 29.5, w, 2.2), const [0xFFD79A66, 0xFF6B3D24]));
      roof(top + 53, 11, 4);
    }
    roof(top + 2, 18, 6);

    // Tầng trệt: cửa gỗ sáng đèn, ánh sáng đổ ra thềm
    final door = Rect.fromLTWH(x + w * 0.39, base - 28, w * 0.22, 28);
    drawGlow(canvas, door.bottomCenter, 30, 0xFFFFC45E, 0.6);
    canvas
      ..drawRect(door.inflate(2.6), verticalGradient(door, const [0xFF7A4A2C, 0xFF3E2214]))
      ..drawRect(door, verticalGradient(door, const [0xFFFFF0B4, 0xFFFFA83F]));
    for (final dx in [door.left, door.right - door.width * 0.3]) {
      canvas.drawRect(Rect.fromLTWH(dx, door.top, door.width * 0.3, door.height), sideGradient(dx, dx + door.width * 0.3, const [0xFF9A6238, 0xFF4E2C19]));
    }
    window(x + w * 0.1, base - 25, w * 0.17, 14);
    window(x + w * 0.73, base - 25, w * 0.17, 14);
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;
    _water.paint(canvas, wave);

    // Ánh đèn lồng loang dài trên mặt sông
    for (var i = 0; i < slots; i++) {
      final open = SceneArt.openness(i, bloom);
      if (open <= 0) continue;
      final x = _hook(i).dx;
      for (var k = 0; k < 4; k++) {
        final w = (9 - k) * (0.7 + 0.3 * sin(wave * 9 + i + k * 1.9));
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x + 2.5 * sin(wave * 6 + i + k), 238.0 + k * 7), width: w * 2, height: 2.6),
          fillPaint(mix(_silks[i % _silks.length], 0xFFFFE9A8, 0.35), (0.6 - k * 0.12) * open),
        );
      }
    }
    _rower(canvas, Offset(((t + 0.35) % 1) * 495 - 60, 251 + sin(wave * 6)), wave);

    for (var line = 0; line < _strings.length; line++) {
      final path = Path();
      for (var i = 0; i <= 24; i++) {
        final p = _onString(line, i / 24);
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, strokePaint(0xFF3A1D14, 1.1, 0.85));
    }
    for (var i = 0; i < slots; i++) {
      final sway = 0.11 * sin(wave * 5 + i * 1.4) + 0.04 * sin(wave * 11 + i * 2.2);
      _lantern(canvas, _hook(i), SceneArt.openness(i, bloom), sway, i, 0.92 + 0.08 * sin(wave * 9 + i * 2));
    }

    // Cánh hoa giấy bay theo gió, lật sáng lật tối
    for (var i = 0; i < 11; i++) {
      final p = (t * (2 + i % 2) + i * 0.171) % 1;
      final turn = sin(wave * 7 + i);
      canvas
        ..save()
        ..translate((i * 67 + 90 * p + 16 * sin(wave * 4 + i)) % 400 - 12, 330 * p - 18)
        ..rotate(wave * 3 + i)
        ..scale(1, 0.25 + 0.75 * turn.abs())
        ..drawPath(petalPath(i % 4 == 0 ? 11 : 8), fillPaint(mix(0xFFC93A78, 0xFFFFC2DA, 0.5 + 0.5 * turn), 0.95))
        ..restore();
    }
    // Bụi nắng chiều
    for (var i = 0; i < 12; i++) {
      final p = (t * (1 + i % 3) + i * 0.19) % 1;
      drawGlow(canvas, Offset((i * 83) % 375 + 16 * sin(wave * 2 + i), 240 - 150 * p), i % 4 == 0 ? 7 : 3, 0xFFFFE0A0, 0.6 * sin(pi * p));
    }
  }

  /// Một đèn lồng lớn và lá cây nhoè sát ống kính.
  @override
  void paintFront(Canvas canvas) {
    const at = Offset(356, 24);
    drawGlow(canvas, at, 52, 0xFFFF9A4A, 0.55);
    canvas
      ..drawLine(const Offset(356, -24), const Offset(356, 4), blurPaint(0xFF3A1D14, 1)..strokeWidth = 2)
      ..drawOval(
        Rect.fromCenter(center: at, width: 50, height: 40),
        Paint()
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2)
          ..shader = Gradient.radial(at, 27, const [Color(0xFFFFE7A0), Color(0xFFF2512F), Color(0xFF9E1D1D)], const [0, 0.55, 1]),
      )
      ..drawRect(Rect.fromCenter(center: at + const Offset(0, 21), width: 18, height: 5), blurPaint(0xFF5A2A18, 1.4))
      ..drawRect(Rect.fromCenter(center: at - const Offset(0, 21), width: 18, height: 5), blurPaint(0xFF5A2A18, 1.4));
    for (final dx in const [-5.0, 0.0, 5.0]) {
      canvas.drawLine(at + Offset(dx, 23), at + Offset(dx * 1.3, 42), blurPaint(0xFFD8402B, 1.2)..strokeWidth = 2.4);
    }
    final random = Random(6);
    for (var i = 0; i < 22; i++) {
      final from = Offset(-22 + random.nextDouble() * 30, 322 - random.nextDouble() * 62);
      final a = -pi * (0.1 + 0.55 * random.nextDouble());
      canvas.drawPath(leafPath(from, from + Offset(cos(a), sin(a)) * 24, 6), blurPaint(const [0xFF24401F, 0xFF3F6A2C, 0xFFB42F68][i % 3], 2));
    }
  }

  /// Thuyền nan và người chèo đội nón lá.
  void _rower(Canvas canvas, Offset at, double wave) {
    final stroke = sin(wave * 12), lean = 0.07 * stroke;
    drawShadow(canvas, at + const Offset(0, 6), 78, 13, 0.7, color: 0xFF140D22);
    canvas
      ..save()
      ..translate(at.dx, at.dy);
    // Sóng rẽ hai bên mũi thuyền
    for (var k = 0; k < 4; k++) {
      final p = (wave / (2 * pi) * 12 + k / 4) % 1;
      canvas.drawLine(Offset(-26 - 26 * p, 5 + 3 * p), Offset(-36 - 30 * p, 5 + 4 * p), strokePaint(0xFFFFE3B8, 1.4, 0.6 * (1 - p)));
    }
    Sprites.draw(canvas, 'rowBoat', (canvas) {
      final side = Path()
        ..moveTo(-33, -9)
        ..quadraticBezierTo(0, 2, 34, -10)
        ..quadraticBezierTo(22, 6, 0, 6)
        ..quadraticBezierTo(-22, 6, -33, -9)
        ..close();
      canvas
        ..drawPath(
          Path()
            ..moveTo(-33, -9)
            ..quadraticBezierTo(0, -7, 34, -10)
            ..quadraticBezierTo(0, 2, -33, -9)
            ..close(),
          fillPaint(0xFF26140D),
        )
        ..drawPath(side, verticalGradient(const Rect.fromLTWH(-33, -10, 67, 16), const [0xFFB87D4E, 0xFF6A3F26, 0xFF25120B]))
        ..drawPath(
          Path()
            ..moveTo(-33, -9)
            ..quadraticBezierTo(0, 2, 34, -10),
          strokePaint(0xFFFFCF96, 1.2),
        );
    });
    canvas
      ..translate(-4, -4)
      ..rotate(lean);
    Sprites.draw(canvas, 'rower', (canvas) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(-6, 2)
            ..quadraticBezierTo(-7, -15, 0, -18)
            ..quadraticBezierTo(7, -15, 6, 2)
            ..close(),
          sideGradient(-6, 6, const [0xFFE07AA6, 0xFF9A3F70, 0xFF45183A]),
        )
        ..drawCircle(const Offset(0, -20), 4, ballPaint(const Offset(0, -20), 4, 0xFFFFDCB4, 0xFFE3AC80, 0xFF9C6443, light: const Offset(-0.4, -0.3)))
        ..drawPath(
          Path()
            ..moveTo(-12, -20)
            ..quadraticBezierTo(-4, -25, 0, -31)
            ..quadraticBezierTo(4, -25, 12, -20)
            ..quadraticBezierTo(0, -16.5, -12, -20)
            ..close(),
          sideGradient(-12, 12, const [0xFFFFF6D2, 0xFFF3D793, 0xFF9C7440]),
        );
    });
    canvas
      ..drawLine(Offset(-3, -11), Offset(-7 + 3 * stroke, -6), strokePaint(0xFFE3AC80, 2.2))
      ..drawLine(Offset(-3, -15), Offset(-17 + 9 * stroke, 10), strokePaint(0xFF7A4E2E, 1.7))
      ..drawOval(Rect.fromCenter(center: Offset(-17 + 9 * stroke, 10), width: 4, height: 8), fillPaint(0xFF9A683F))
      ..restore();
  }

  /// Hoa giấy và đốm lửa đèn toả ra.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    drawGlow(canvas, at, 50 * (0.5 + age), 0xFFFFC45E, 0.85 * (1 - age));
    drawBurst(canvas, at, age, count: 16, reach: 50, fall: 34, piece: (canvas, i, fade) {
      if (i.isEven) {
        canvas.drawPath(petalPath(9), fillPaint(_silks[i % _silks.length], fade));
      } else {
        drawGlow(canvas, Offset.zero, 5, 0xFFFFD98A, fade);
      }
    });
  }

  /// Chưa học thì đèn còn tối màu, học rồi thì bừng sáng.
  void _lantern(Canvas canvas, Offset hook, double open, double sway, int i, double flicker) {
    canvas
      ..save()
      ..translate(hook.dx, hook.dy)
      ..rotate(sway)
      ..scale(0.76 + 0.34 * SceneArt.pop(open));
    if (open > 0) {
      drawGlow(canvas, const Offset(0, 15), 40 * flicker, mix(_silks[i % _silks.length], 0xFFFFC45E, 0.6), 0.75 * open);
    }
    if (open < 1) Sprites.draw(canvas, 'lanternOff', (canvas) => _lanternBody(canvas, 0xFF8A7468, lit: false));
    if (open > 0) {
      final silk = _silks[i % _silks.length];
      if (open < 1) canvas.saveLayer(const Rect.fromLTWH(-20, -2, 40, 44), Paint()..color = Color.fromRGBO(0, 0, 0, open));
      Sprites.draw(canvas, ('lantern', silk), (canvas) => _lanternBody(canvas, silk, lit: true));
      if (open < 1) canvas.restore();
      // Lửa trong đèn bập bùng
      drawGlow(canvas, const Offset(0, 17), 9 * flicker, 0xFFFFFCE0, 0.85 * open * flicker);
    }
    for (final x in const [-2.0, 0.0, 2.0]) {
      canvas.drawLine(Offset(x, 28), Offset(x * 1.3 - sway * 26, 37), strokePaint(open > 0.5 ? _silks[i % _silks.length] : 0xFF8A7468, 1.2));
    }
    canvas.restore();
  }

  void _lanternBody(Canvas canvas, int silk, {required bool lit}) {
    const body = Rect.fromLTWH(-13, 6, 26, 20);
    final dark = mix(silk, 0xFF1E0810, 0.55);
    canvas
      ..drawLine(Offset.zero, const Offset(0, 5), strokePaint(0xFF3A1D14, 1.2))
      ..drawOval(
        body,
        Paint()
          ..shader = Gradient.radial(body.center, 14, [Color(lit ? mix(silk, 0xFFFFF3B0, 0.85) : mix(silk, 0xFFFFFFFF, 0.2)), Color(silk), Color(dark)], const [0, 0.6, 1]),
      );
    // Nan đèn cong theo khối cầu
    for (final half in const [3.2, 7.5, 11.0]) {
      canvas.drawOval(Rect.fromLTRB(-half, 6, half, 26), strokePaint(dark, 0.7, 0.55));
    }
    canvas
      ..drawOval(const Rect.fromLTWH(-9, 8, 7, 5), fillPaint(0xFFFFFFFF, lit ? 0.5 : 0.22));
    for (final y in const [4.0, 25.0]) {
      final cap = Rect.fromLTWH(-5.5, y, 11, 3.4);
      canvas.drawRRect(RRect.fromRectAndRadius(cap, const Radius.circular(1.2)), sideGradient(-5.5, 5.5, const [0xFF7A4A22, 0xFFFFDA8C, 0xFF6B3A1B]));
    }
  }
}
