import 'dart:math';
import 'dart:ui';

import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/theme/scenes/scene_fx.dart';

/// Buổi sáng: ruộng bậc thang vùng cao, mỗi từ đã học là một khóm lúa chín vàng.
/// Nắng chiếu từ bên phải.
class TerraceArt extends SceneArt {
  const TerraceArt();

  static const _spots = [
    Offset(196, 214), Offset(126, 246), Offset(262, 226), Offset(48, 238), Offset(318, 240), Offset(164, 250),
    Offset(226, 250), Offset(88, 260), Offset(284, 260), Offset(24, 260), Offset(350, 262), Offset(190, 266),
  ];
  static const _sun = Offset(268, 70);

  /// Mép trên, màu sáng và màu tối của từng bậc, từ xa tới gần.
  static const _steps = [
    (138.0, 0xFFCFDD8C, 0xFF8FAE5E), (149.0, 0xFFF6E08A, 0xFFC0A648), (162.0, 0xFFBFDB7C, 0xFF769F4C),
    (177.0, 0xFFFBDD78, 0xFFC09E3E), (195.0, 0xFFACD26E, 0xFF5E8E42), (216.0, 0xFF9CC964, 0xFF4F8039),
    (241.0, 0xFF8ABD58, 0xFF406F32), (270.0, 0xFF76AA4B, 0xFF2F5A2A),
  ];

  @override
  Offset spot(int i) => _spots[i] - const Offset(0, 24);

  /// Các bậc uốn theo cùng một sườn đồi nên lệch nhau từ từ.
  static double _edge(int step, double x) {
    final near = 0.5 + step * 0.11;
    return _steps[step].$1 + near * (9 * sin(x / 62 + step * 0.42) + 4 * sin(x / 27 + step * 0.9)) - 10 * (1 - step / 8) * sin(pi * x / 375);
  }

  static double _bank(int step) => 3.5 + step * 1.25;

  static Path _below(double Function(double x) edge, [double Function(double x)? low]) {
    final path = Path()..moveTo(-20, edge(-20));
    for (var x = -15.0; x <= 395; x += 5) {
      path.lineTo(x, edge(x));
    }
    if (low == null) {
      path
        ..lineTo(395, 320)
        ..lineTo(-20, 320);
    } else {
      for (var x = 395.0; x >= -20; x -= 5) {
        path.lineTo(x, low(x));
      }
    }
    return path..close();
  }

  @override
  void paintFar(Canvas canvas) {
    canvas.drawRect(scenePage, verticalGradient(const Rect.fromLTWH(0, -20, 375, 190), const [0xFF8FB4D9, 0xFFF3C3A8, 0xFFFFE0A8, 0xFFFFF3D2]));
    drawGlow(canvas, _sun, 200, 0xFFFFE7A0, 0.8);

    // Ba dãy núi có sườn sáng sườn tối, càng xa càng chìm vào sương
    for (final (base, rise, span, shift, lit, shade, haze) in const [
      (100.0, 30.0, 44.0, 0.4, 0xFFF3CDB2, 0xFF8E93B5, 0.5),
      (120.0, 27.0, 36.0, 2.2, 0xFFD7D3A0, 0xFF55809A, 0.3),
      (140.0, 22.0, 50.0, 4.3, 0xFFB9D08A, 0xFF3A7470, 0.14),
    ]) {
      double ridge(double x) => base - rise * sin(x / span + shift) - rise * 0.35 * sin(x / (span * 0.37) + shift * 2) - 5 * (fbm(x / 9, shift) - 0.5);
      drawMesh(
        canvas,
        left: -20,
        right: 395,
        top: ridge,
        bottom: (_) => 172,
        cell: 2.4,
        rows: 30,
        color: (x, y, v) {
          final down = y - ridge(x);
          // Sống núi toả chéo từ đỉnh xuống
          final fold = 0.9 * relief(x / 24 + down / 30 + shift * 9, down / 30 + shift) + 0.45 * relief(x / 11 - down / 22, down / 14 + shift);
          final slope = (ridge(x - 5) - ridge(x + 5)) * -0.03;
          final body = mix(shade, lit, 0.45 + fold + slope);
          return mix(body, 0xFFFFEBCB, haze + v * 0.75);
        },
      );
    }
  }

  @override
  void paintMotion(Canvas canvas, double t) {
    final wave = 2 * pi * t;
    drawSun(canvas, _sun, 24, wave);
    for (final (start, y, w, laps, a, shape) in const [(0.05, 44.0, 84.0, 1, 0.9, 0), (0.55, 26.0, 62.0, 1, 0.8, 1)]) {
      drawPuffCloud(canvas, Offset(((start + t * laps) % 1) * 535 - 80, y), w, a, lit: 0xFFFFF8EA, dark: 0xFFEBB49C, shape: shape);
    }

    // Biển mây luồn giữa các dãy núi
    for (var i = 0; i < 12; i++) {
      final x = ((i * 0.137 + t * (1 + i % 2)) % 1) * 635 - 130;
      canvas
        ..save()
        ..translate(x, 110.0 + (i * 11) % 32 + 2 * sin(wave * 3 + i))
        ..scale(1, 0.2);
      drawGlow(canvas, Offset.zero, 62 + (i * 17) % 48, i.isEven ? 0xFFFFFFFF : 0xFFFFE9CC, 0.72);
      canvas.restore();
    }

    // Đàn cò trắng
    final flight = (t * 2 + 0.2) % 1;
    for (final (dx, dy, k) in const [(0.0, 0.0, 0.0), (-19.0, -8.0, 0.7), (-20.0, 9.0, 1.3), (-39.0, -15.0, 2.0), (-40.0, 17.0, 2.6)]) {
      _egret(canvas, Offset(flight * 520 - 60 + dx, 100 - 24 * sin(pi * flight) + dy + sin(wave * 9 + k)), sin(wave * 34 + k));
    }
  }

  void _egret(Canvas canvas, Offset at, double beat) {
    canvas
      ..save()
      ..translate(at.dx, at.dy);
    for (final (far, color) in const [(true, 0xFFD5DCE6), (false, 0xFFFFFFFF)]) {
      final tip = Offset(far ? 1 : -4, -9 * beat + (far ? -1 : 0));
      canvas.drawPath(
        Path()
          ..moveTo(3, 0)
          ..quadraticBezierTo(tip.dx + 4, tip.dy * 0.9 - 1.5, tip.dx, tip.dy)
          ..quadraticBezierTo(tip.dx - 1, tip.dy * 0.35, -4, 1)
          ..close(),
        fillPaint(color),
      );
      if (far) {
        canvas
          ..drawOval(const Rect.fromLTWH(-6, -1.4, 12, 3.2), fillPaint(0xFFF4F6FA))
          ..drawLine(const Offset(5, 0), const Offset(9, -1.6), strokePaint(0xFFFFFFFF, 1.3))
          ..drawLine(const Offset(9, -1.6), const Offset(12, -1.2), strokePaint(0xFFE9A13B, 0.9))
          ..drawLine(const Offset(-5, 0.6), const Offset(-11, 1.2), strokePaint(0xFF6C6A66, 0.8));
      }
    }
    canvas.restore();
  }

  @override
  void paintNear(Canvas canvas) {
    final random = Random(5);
    for (var i = 0; i < _steps.length; i++) {
      final (_, light, dark) = _steps[i];
      final bank = _bank(i);
      double low(double x) => i + 1 < _steps.length ? _edge(i + 1, x) + 2 : 322;
      double sunny(double x) => exp(-pow((x - _sun.dx) / 210, 2));

      // Vách đất dựng đứng: mép cỏ hứng nắng, chân vách tối
      drawMesh(
        canvas,
        left: -20,
        right: 395,
        top: (x) => _edge(i, x),
        bottom: (x) => _edge(i, x) + bank + 1,
        rows: 6,
        color: (x, y, v) => mix(mix(0xFF9DB657, 0xFF4B4A26, v * 1.1), 0xFFFFE9A0, (1 - v) * 0.4 * sunny(x) + relief(x / 7, i + v) * 0.5),
      );
      // Mặt ruộng: tối sát chân vách, sáng dần ra mép ngoài
      drawMesh(
        canvas,
        left: -20,
        right: 395,
        top: (x) => _edge(i, x) + bank,
        bottom: low,
        rows: 14,
        color: (x, y, v) {
          final glow = 0.12 + 0.62 * smooth(0, 0.55, v) + 0.35 * (fbm(x / 26, y / 8 + i * 5) - 0.5) + 0.3 * sunny(x);
          return mix(mix(dark, light, glow), 0xFFFFF0B4, max(0, glow - 0.8) * 0.9);
        },
      );
      final rim = Path()..moveTo(-20, _edge(i, -20));
      for (var x = -15.0; x <= 395; x += 5) {
        rim.lineTo(x, _edge(i, x));
      }
      canvas.drawPath(rim, sideGradient(-20, 395, const [0xFFC6CF86, 0xFFFFF8D6, 0xFFE8E3A4])
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9 + i * 0.16);

      // Hàng lúa li ti: lớp tối làm bóng, lớp sáng hứng nắng
      for (final (shift, color, alpha) in [(0.9, dark, 0.7), (0.0, mix(light, 0xFFFFFFFF, 0.35), 0.75)]) {
        final rows = Path();
        final scatter = Random(40 + i);
        for (var n = 0; n < 130; n++) {
          final x = -15 + scatter.nextDouble() * 405;
          final from = _edge(i, x) + bank + 2, y = from + scatter.nextDouble() * max(2, low(x) - from - 2) + shift;
          final h = 1.6 + i * 0.75;
          for (final lean in const [-0.45, 0.0, 0.45]) {
            rows
              ..moveTo(x + shift, y)
              ..quadraticBezierTo(x + shift + h * lean * 0.3, y - h * 0.6, x + shift + h * lean, y - h);
          }
        }
        canvas.drawPath(rows, strokePaint(color, 0.6 + i * 0.07, alpha));
      }
      // Bụi cây trên bờ
      for (var n = 0; n < 3 - i ~/ 3; n++) {
        final x = random.nextDouble() * 375;
        if (i > 4 || (i > 1 && (x > 285 || x < 110))) continue;
        drawBush(canvas, Offset(x, _edge(i, x) + bank * 0.6), 3.2 + i * 0.9, seed: i * 10 + n);
      }
      if (i == 2) {
        drawBush(canvas, Offset(292, _edge(3, 292) + 2), 11, seed: 4);
        drawBush(canvas, Offset(366, _edge(3, 366) + 1), 13, seed: 8);
        _stiltHouse(canvas, 303, _edge(3, 322) + 3);
      }
      if (i == 3) {
        drawBush(canvas, Offset(30, _edge(4, 30) + 2), 12, seed: 6);
        _stiltHouse(canvas, 42, _edge(4, 62) + 3, size: 0.86);
      }
    }
    drawVignette(canvas, 0xFF17301A, 0.28);
  }

  /// Nhà sàn nhìn chéo, thấy mặt trước và hông phải. [x], [base] là góc dưới trái.
  void _stiltHouse(Canvas canvas, double x, double base, {double size = 1}) {
    Path quad(double ax, double ay, double bx, double by, double cx, double cy, double dx, double dy) => Path()
      ..moveTo(ax, ay)
      ..lineTo(bx, by)
      ..lineTo(cx, cy)
      ..lineTo(dx, dy)
      ..close();

    canvas
      ..save()
      ..translate(x, base)
      ..scale(size);
    drawShadow(canvas, const Offset(18, 1), 88, 15, 0.65);
    for (final (leg, y) in const [(46.0, -4.0), (55.0, -5.0), (3.0, 0.0), (15.0, 0.0), (28.0, 0.0), (40.0, 0.0)]) {
      canvas.drawRect(Rect.fromLTWH(leg - 1.3, y - 13, 2.6, 13), sideGradient(leg - 1.3, leg + 1.3, const [0xFF3A2415, 0xFF94683F]));
    }
    canvas
      // Gầm sàn tối
      ..drawPath(quad(0, -13, 42, -13, 57, -18, 57, -14), fillPaint(0xFF2A1A10, 0.8))
      // Mặt trước và hông
      ..drawRect(const Rect.fromLTWH(0, -29, 42, 16), verticalGradient(const Rect.fromLTWH(0, -29, 42, 16), const [0xFF6B4427, 0xFFB5824F]))
      ..drawPath(quad(42, -29, 57, -33, 57, -17, 42, -13), verticalGradient(const Rect.fromLTWH(42, -33, 15, 20), const [0xFF9A6A3D, 0xFFE2AD6E]));
    for (var i = 1; i < 11; i++) {
      canvas.drawLine(Offset(i * 3.9, -28), Offset(i * 3.9, -13), strokePaint(0xFF50301A, 0.5, 0.55));
    }
    for (final wx in const [6.0, 30.0]) {
      drawGlow(canvas, Offset(wx + 3.5, -21), 8, 0xFFFFC66B, 0.5);
      canvas
        ..drawRect(Rect.fromLTWH(wx - 0.8, -25.8, 8.6, 8.6), fillPaint(0xFF412614))
        ..drawRect(Rect.fromLTWH(wx, -25, 7, 7), verticalGradient(Rect.fromLTWH(wx, -25, 7, 7), const [0xFFFFF3C4, 0xFFFFB655]));
    }
    canvas
      ..drawRect(const Rect.fromLTWH(17.5, -26, 8, 13), fillPaint(0xFF2E1B0F))
      ..drawRect(const Rect.fromLTWH(-3, -14, 46, 2), fillPaint(0xFFC79660))
      ..drawPath(quad(43, -14, 59, -18.5, 59, -16.5, 43, -12), fillPaint(0xFFE9BE87));
    for (var i = 0; i < 4; i++) {
      canvas.drawLine(Offset(17.5 - i * 1.8, -10.0 + i * 3), Offset(24.5 - i * 1.8, -10.0 + i * 3), strokePaint(0xFFB98B58, 1.3));
    }

    // Mái: mặt trước và chái hông, có lớp lá và bóng hắt dưới mái
    final front = Path()
      ..moveTo(-8, -24)
      ..quadraticBezierTo(4, -35, 9, -49)
      ..lineTo(41, -51)
      ..quadraticBezierTo(42, -36, 47, -25)
      ..close();
    final side = Path()
      ..moveTo(47, -25)
      ..quadraticBezierTo(42, -36, 41, -51)
      ..quadraticBezierTo(50, -40, 65, -31)
      ..close();
    canvas
      ..drawPath(front.shift(const Offset(0, 2.6)), fillPaint(0xFF1F1209, 0.45))
      ..drawPath(front, verticalGradient(const Rect.fromLTWH(0, -51, 50, 27), const [0xFF6F5230, 0xFFA98552]))
      ..drawPath(side, verticalGradient(const Rect.fromLTWH(41, -51, 24, 26), const [0xFFC9A468, 0xFFF0CF8F]))
      ..save()
      ..clipPath(Path.combine(PathOperation.union, front, side));
    final random = Random(9);
    for (var i = 0; i < 90; i++) {
      final down = random.nextDouble(), px = -6 + random.nextDouble() * 70;
      final py = -50 + 26 * down;
      canvas.drawLine(Offset(px, py), Offset(px + (px - 25) * 0.09, py + 5), strokePaint(random.nextBool() ? 0xFFE0BE82 : 0xFF503A20, 0.6, 0.55));
    }
    canvas
      ..restore()
      ..drawLine(const Offset(8.5, -49.5), const Offset(41.5, -51.5), strokePaint(0xFFE9CD95, 1.8))
      ..restore();
  }

  @override
  void paintOver(Canvas canvas, double t, int slots, double bloom) {
    final wave = 2 * pi * t;

    // Gió đùa trên mặt ruộng: các dải sáng lướt từ trái sang phải
    for (var i = 4; i < _steps.length; i++) {
      final slide = (t * 8 + i * 0.13) % 1 * 130;
      canvas.drawPath(
        _fields[i - 4],
        Paint()
          ..shader = Gradient.linear(
            Offset(slide, 0),
            Offset(slide + 130, 34),
            const [Color(0x00FFF6C0), Color(0x4DFFF6C0), Color(0x00FFF6C0), Color(0x00FFF6C0)],
            const [0, 0.25, 0.5, 1],
            TileMode.repeated,
          ),
      );
    }

    // Khói bếp nhà sàn
    for (var i = 0; i < 6; i++) {
      final p = (t * 5 + i / 6) % 1;
      drawGlow(canvas, Offset(334 + 13 * p + 3 * sin(wave * 5 + i), _edge(3, 322) - 46 - 36 * p), 4 + 9 * p, 0xFFFFFFFF, 0.55 * sin(pi * p));
    }

    _buffalo(canvas, Offset(112 + 9 * sin(wave), _edge(4, 112) + 16), wave);

    // Gió lùa từng đợt từ trái sang phải
    double wind(double x) => 0.15 * sin(wave * 8 - x / 42) + 0.06 * sin(wave * 15 - x / 19);
    final order = [for (var i = 0; i < slots; i++) i]..sort((a, b) => _spots[a].dy.compareTo(_spots[b].dy));
    for (final i in order) {
      _rice(canvas, _spots[i], SceneArt.openness(i, bloom), wind(_spots[i].dx), i);
    }

    // Chuồn chuồn
    for (final (x, y, k) in const [(150.0, 196.0, 0.0), (282.0, 200.0, 2.2)]) {
      final o = Offset(x + 38 * sin(wave * 2 + k), y + 10 * sin(wave * 4 + k) + sin(wave * 23));
      canvas
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(0.5 * cos(wave * 2 + k));
      for (final side in const [-1.0, 1.0]) {
        canvas
          ..save()
          ..rotate(side * (0.25 + 0.3 * sin(wave * 90 + k)))
          ..drawOval(Rect.fromLTWH(-1.6, side < 0 ? -8 : 0, 3.2, 8), fillPaint(0xFFFFFFFF, 0.7))
          ..restore();
      }
      canvas
        ..drawLine(const Offset(-8, 0), const Offset(2, 0), strokePaint(0xFFD0402B, 1.5))
        ..drawCircle(const Offset(3, 0), 1.6, fillPaint(0xFF7E2418))
        ..restore();
    }

    // Bụi nắng bay lên
    for (var i = 0; i < 20; i++) {
      final p = (t * (2 + i % 3) + i * 0.137) % 1;
      drawGlow(canvas, Offset((i * 61) % 375 + 14 * sin(wave * 3 + i), 285 - 160 * p), i % 5 == 0 ? 6 : 3.2, 0xFFFFF6C9, 0.85 * sin(pi * p));
    }
  }

  static final _fields = [
    for (var i = 4; i < _steps.length; i++)
      _below((x) => _edge(i, x) + _bank(i), i + 1 < _steps.length ? (x) => _edge(i + 1, x) : null),
  ];

  /// Lá lúa nhoè ở hai góc dưới và cành tre ở góc trên.
  @override
  void paintFront(Canvas canvas) {
    for (final (x, y, tx, ty, w, c) in const [
      (-16.0, 312.0, 14.0, 214.0, 7.0, 0xFF3F7434), (0.0, 314.0, 46.0, 236.0, 7.0, 0xFF5E9440), (-20.0, 300.0, -4.0, 196.0, 8.0, 0xFF2C5A2A),
      (392.0, 312.0, 362.0, 208.0, 7.0, 0xFF3F7434), (376.0, 316.0, 334.0, 240.0, 7.0, 0xFF6DA046), (398.0, 300.0, 384.0, 190.0, 8.0, 0xFF2C5A2A),
    ]) {
      canvas.drawPath(leafPath(Offset(x, y), Offset(tx, ty), w), blurPaint(c, 1.8, 0.95));
    }
    canvas.drawPath(
      Path()
        ..moveTo(396, -6)
        ..quadraticBezierTo(352, 4, 318, 26),
      blurPaint(0xFF4D6E2E, 1.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    for (final (x, y, tx, ty) in const [(372.0, 1.0, 352.0, 34.0), (362.0, 4.0, 372.0, 40.0), (346.0, 9.0, 322.0, 40.0), (338.0, 13.0, 346.0, 46.0), (322.0, 23.0, 296.0, 38.0), (320.0, 24.0, 314.0, 54.0), (380.0, 0.0, 392.0, 36.0)]) {
      canvas.drawPath(leafPath(Offset(x, y), Offset(tx, ty), 4.5), blurPaint(x > 345 ? 0xFF3C6B2C : 0xFF6F9C3E, 1.3, 0.95));
    }
  }

  /// Trâu thong thả bước, trên lưng có em bé đội nón.
  void _buffalo(Canvas canvas, Offset at, double wave) {
    final way = cos(wave) >= 0 ? 1.0 : -1.0;
    final nod = 1.5 * sin(wave * 8);
    drawShadow(canvas, at + const Offset(-2, 0), 46, 9, 0.65);
    canvas
      ..save()
      ..translate(at.dx, at.dy)
      ..scale(way, 1);
    for (final (x, k, back) in const [(-8.0, 1.6, true), (8.0, 4.7, true), (-11.0, 0.0, false), (5.0, 3.1, false)]) {
      final step = 2.4 * sin(wave * 14 + k);
      canvas.drawPath(
        Path()
          ..moveTo(x, -10)
          ..quadraticBezierTo(x + 1, -5, x + step, 0),
        strokePaint(back ? 0xFF2E2723 : 0xFF5E534B, 3.4),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(-15, -15)
        ..quadraticBezierTo(-21, -11, -19 - 2 * sin(wave * 14), -3),
      strokePaint(0xFF3B332E, 1.4),
    );
    Sprites.draw(canvas, 'buffalo', (canvas) {
      final body = Path()
        ..moveTo(-16, -13)
        ..cubicTo(-16, -21, -6, -20, 0, -19)
        ..cubicTo(8, -21, 15, -19, 15, -13)
        ..cubicTo(15, -6, 8, -5, 0, -5)
        ..cubicTo(-9, -4, -16, -6, -16, -13)
        ..close();
      canvas
        ..drawPath(body, Paint()..shader = Gradient.radial(const Offset(3, -18), 20, const [Color(0xFFA39386), Color(0xFF665A51), Color(0xFF2F2824)], const [0, 0.45, 1]))
        ..drawPath(
          Path()
            ..moveTo(-12, -18)
            ..quadraticBezierTo(0, -20.5, 12, -18),
          strokePaint(0xFFE8D3B4, 1, 0.6),
        );
    });
    canvas
      ..save()
      ..translate(0, nod);
    Sprites.draw(canvas, 'buffaloHead', (canvas) {
      canvas
        ..drawPath(
          Path()
            ..moveTo(15, -18)
            ..quadraticBezierTo(18, -28, 9, -29),
          strokePaint(0xFF9F9482, 2),
        )
        ..drawPath(
          Path()
            ..moveTo(11, -20)
            ..cubicTo(18, -22, 26, -17, 26, -12)
            ..cubicTo(26, -9, 20, -9, 17, -11)
            ..close(),
          Paint()..shader = Gradient.radial(const Offset(19, -19), 14, const [Color(0xFF9A8A7D), Color(0xFF554A43), Color(0xFF322A26)], const [0, 0.5, 1]),
        )
        ..drawPath(
          Path()
            ..moveTo(13, -19)
            ..quadraticBezierTo(5, -28, 1, -22),
          strokePaint(0xFFF2E7D0, 2.2),
        )
        ..drawCircle(const Offset(19.5, -16), 1, fillPaint(0xFF120D0A))
        ..drawCircle(const Offset(19.8, -16.3), 0.4, fillPaint(0xFFFFFFFF));
    });
    canvas.restore();
    Sprites.draw(canvas, 'buffaloBoy', (canvas) {
      canvas
        ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -30, 9, 12), const Radius.circular(3.5)), sideGradient(-6, 3, const [0xFF8E2E24, 0xFFE2604B]))
        ..drawLine(const Offset(0, -20), const Offset(4, -13), strokePaint(0xFF2F4B7C, 3.2))
        ..drawLine(const Offset(0, -27), const Offset(7, -22), strokePaint(0xFFE9B78D, 2))
        ..drawCircle(const Offset(-1.5, -32), 3.6, ballPaint(const Offset(-1.5, -32), 3.6, 0xFFFFDDB8, 0xFFEDBB90, 0xFFB57B52))
        ..drawPath(
          Path()
            ..moveTo(-10, -32.5)
            ..quadraticBezierTo(-4, -37, -1.5, -41)
            ..quadraticBezierTo(1, -37, 7, -32.5)
            ..quadraticBezierTo(-1.5, -30, -10, -32.5)
            ..close(),
          sideGradient(-10, 7, const [0xFFB98E4C, 0xFFFFF1C4, 0xFFF3D58F]),
        );
    });
    canvas.restore();
  }

  /// Hạt lúa vàng tung lên.
  @override
  void paintTouch(Canvas canvas, Offset at, double age) {
    drawGlow(canvas, at, 40 * (0.5 + age), 0xFFFFEFB0, 0.8 * (1 - age));
    drawBurst(canvas, at, age, count: 18, reach: 52, fall: 40, piece: (canvas, i, fade) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 3.4, height: 7),
        fillPaint(const [0xFFF5C542, 0xFFE59F2C, 0xFFFFE28A][i % 3], fade),
      );
    });
  }

  /// Khóm mạ xanh, chín dần thành bông lúa vàng trĩu xuống.
  void _rice(Canvas canvas, Offset root, double open, double sway, int seed) {
    drawShadow(canvas, root + const Offset(-4, 1), 34, 8, 0.6);
    canvas
      ..save()
      ..translate(root.dx, root.dy)
      // Gốc đứng yên, ngọn ngả theo gió
      ..skew(-sway, 0);
    if (open == 0 || open == 1) {
      Sprites.draw(canvas, ('rice', open, seed % 2), (canvas) => _riceBody(canvas, open, seed));
    } else {
      _riceBody(canvas, open, seed);
    }
    canvas.restore();
  }

  void _riceBody(Canvas canvas, double open, int seed) {
    final pop = SceneArt.pop(open);
    final height = 14 + 15 * pop;
    // Hàng sau tối hơn hàng trước
    for (final (back, rise, dim) in const [(true, 1.08, 0.38), (false, 1.0, 0.0)]) {
      for (var i = -4; i <= 4; i++) {
        final h = height * rise * (0.66 - 0.045 * i.abs());
        final x = i * 1.7 + (back ? 0.9 : 0);
        final lit = mix(0xFF3E7A31, 0xFF9CCB5A, (i + 4) / 8);
        canvas.drawPath(leafPath(Offset(x, 0), Offset(x * 2.3, -h), 1.9), fillPaint(mix(lit, 0xFF16341A, dim)));
      }
      if (open <= 0) continue;
      for (var i = -3; i <= 3; i++) {
        final h = height * rise * (1 - 0.05 * i.abs());
        final tip = Offset(i * (2.6 + 0.9 * pop) + (back ? 1.5 : 0), -h);
        canvas.drawPath(
          Path()
            ..moveTo(i * 1.7, 0)
            ..quadraticBezierTo(i * 2.1, -h * 0.6, tip.dx, tip.dy),
          strokePaint(mix(0xFFB6A63E, 0xFF3C4A1C, dim), 1.2),
        );
        // Bông trĩu về phía ngọn nghiêng, hạt to dần rồi thuôn lại
        final side = i == 0 ? (seed.isEven ? 1 : -1) : i.sign;
        for (var g = 0; g < 7; g++) {
          final along = g / 6;
          final p = tip + Offset(side * (0.6 + 5 * along) * pop, (-2 + 12 * along * along) * pop);
          final r = (1.5 + 0.7 * sin(pi * along)) * pop;
          canvas.drawOval(Rect.fromCenter(center: p, width: r * 1.8, height: r * 2.3), fillPaint(mix(mix(0xFFCF7F1E, 0xFFFFC93D, (i + 4) / 7), 0xFF6A4312, dim)));
          if (!back) canvas.drawCircle(p + Offset(r * 0.3, -r * 0.45), r * 0.42, fillPaint(0xFFFFF3B8, 0.9));
        }
      }
    }
  }
}
