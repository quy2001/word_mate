import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Các công cụ tạo khối, ánh sáng và mặt nước dùng chung cho bốn cảnh.

/// Trộn hai màu ARGB.
int mix(int a, int b, double t) {
  final k = (t.clamp(0.0, 1.0) * 256).round(), j = 256 - k;
  int part(int shift) => ((((a >> shift) & 0xFF) * j + ((b >> shift) & 0xFF) * k) >> 8) << shift;
  return part(24) | part(16) | part(8) | part(0);
}

double smooth(double from, double to, double x) {
  final t = ((x - from) / (to - from)).clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

double _hash(int x, int y) {
  var h = (x * 374761393 + y * 668265263) & 0x7FFFFFFF;
  h = ((h ^ (h >> 13)) * 1274126177) & 0x7FFFFFFF;
  return ((h ^ (h >> 16)) & 0xFFFF) / 0xFFFF;
}

double _noise(double x, double y) {
  final xi = x.floor(), yi = y.floor();
  final u = smooth(0, 1, x - xi), v = smooth(0, 1, y - yi);
  final top = _hash(xi, yi) * (1 - u) + _hash(xi + 1, yi) * u;
  final low = _hash(xi, yi + 1) * (1 - u) + _hash(xi + 1, yi + 1) * u;
  return top * (1 - v) + low * v;
}

/// Nhiễu nhiều tầng, từ 0 tới 1, dùng làm bề mặt gồ ghề của núi, đá và tường.
double fbm(double x, double y) =>
    0.5 * _noise(x, y) + 0.27 * _noise(x * 2.1 + 7, y * 2.1) + 0.15 * _noise(x * 4.3, y * 4.3 + 3) + 0.08 * _noise(x * 8.7 + 1, y * 8.7);

/// Độ dốc ngang của bề mặt gồ ghề: dương là sườn quay về bên phải.
double relief(double x, double y) => (fbm(x - 0.12, y) - fbm(x + 0.12, y)) * 5;

/// Lưới màu giữa hai đường [top] và [bottom]. Mỗi đỉnh một màu nên chuyển sáng
/// tối mềm như khối thật. Chỉ dùng cho lớp đứng yên.
void drawMesh(
  Canvas canvas, {
  required double left,
  required double right,
  required double Function(double x) top,
  required double Function(double x) bottom,
  required int Function(double x, double y, double v) color,
  double cell = 3,
  int rows = 24,
}) {
  final cols = max(1, ((right - left) / cell).ceil());
  final points = Float32List((cols + 1) * (rows + 1) * 2);
  final colors = Int32List((cols + 1) * (rows + 1));
  var n = 0;
  for (var r = 0; r <= rows; r++) {
    final v = r / rows;
    for (var c = 0; c <= cols; c++) {
      final x = left + (right - left) * c / cols;
      final high = top(x), y = high + (bottom(x) - high) * v;
      points[n * 2] = x;
      points[n * 2 + 1] = y;
      colors[n++] = color(x, y, v);
    }
  }
  final vertices = Vertices.raw(VertexMode.triangles, points, colors: colors, indices: _gridIndices(cols, rows));
  canvas.drawVertices(vertices, BlendMode.modulate, _white);
}

final _white = Paint()..color = const Color(0xFFFFFFFF);

Uint16List _gridIndices(int cols, int rows) {
  final indices = Uint16List(cols * rows * 6);
  var n = 0;
  for (var r = 0; r < rows; r++) {
    for (var c = 0; c < cols; c++) {
      final i = r * (cols + 1) + c;
      for (final k in [i, i + 1, i + cols + 1, i + 1, i + cols + 1, i + cols + 2]) {
        indices[n++] = k;
      }
    }
  }
  return indices;
}

/// Mặt nước có sóng: lưới đỉnh đổi màu theo độ nghiêng của sóng từng khung hình.
class Water {
  static const _cols = 64, _rows = 42;
  static final _indices = _gridIndices(_cols, _rows);

  final double top;
  final double bottom;

  /// Màu nước ở xa, ở gần, và màu trời hắt lên sườn sóng.
  final int far, near, sky;

  /// Nguồn sáng: vị trí ngang, màu, độ rộng của dải lấp lánh.
  final double lightX;
  final int light;
  final double spread;

  /// Dưới 1 thì nhìn xuyên được xuống bóng phản chiếu đã vẽ bên dưới.
  final double opacity;

  Water({
    required this.top,
    this.bottom = 304,
    required this.far,
    required this.near,
    required this.sky,
    required this.lightX,
    required this.light,
    this.spread = 60,
    this.opacity = 1,
  });

  late final Float32List _points = () {
    final points = Float32List((_cols + 1) * (_rows + 1) * 2);
    var n = 0;
    for (var r = 0; r <= _rows; r++) {
      for (var c = 0; c <= _cols; c++) {
        points[n++] = -12 + 399 * c / _cols;
        points[n++] = top + (bottom - top) * pow(r / _rows, 1.5);
      }
    }
    return points;
  }();
  final _colors = Int32List((_cols + 1) * (_rows + 1));

  void paint(Canvas canvas, double wave) {
    var n = 0;
    for (var r = 0; r <= _rows; r++) {
      final v = r / _rows;
      final body = mix(far, near, v);
      final long = 8 + 22 * v, short = 4 + 11 * v;
      // Mỗi hàng lệch pha ngẫu nhiên để sóng nằm ngang, không thành vệt chéo
      final lag = _hash(r, 5) * 2 * pi;
      for (var c = 0; c <= _cols; c++) {
        final x = _points[n * 2];
        final tilt = 0.46 * sin(x / long + wave * 3 + lag) + 0.32 * sin(x / short - wave * 5 + lag * 1.7) + 0.22 * sin(x / (long * 1.9) + wave * 2 - lag * 2.3);
        var color = tilt > 0 ? mix(body, sky, tilt * 0.62) : mix(body, 0xFF000000, -tilt * 0.2);
        final off = (x - lightX) / (spread * (0.45 + v));
        final glint = exp(-off * off) * pow(max(0, tilt + 0.25), 2);
        color = mix(color, light, glint);
        final solid = opacity + (1 - opacity) * max(0, tilt) * 0.7;
        _colors[n++] = (color & 0xFFFFFF) | ((solid * 255).round() << 24);
      }
    }
    final vertices = Vertices.raw(VertexMode.triangles, _points, colors: _colors, indices: _indices);
    canvas.drawVertices(vertices, BlendMode.modulate, _white);
    vertices.dispose();
  }
}

/// Hình phức tạp chỉ dựng một lần rồi dùng lại, để mỗi khung hình vẽ thật nhanh.
class Sprites {
  static final _ready = <Object, Picture>{};

  static void draw(Canvas canvas, Object key, void Function(Canvas canvas) paint) =>
      canvas.drawPicture(_ready.putIfAbsent(key, () {
        final recorder = PictureRecorder();
        paint(Canvas(recorder));
        return recorder.endRecording();
      }));
}

/// Màu của khối cầu: sáng ở phía [light], tối dần về phía đối diện.
Paint ballPaint(Offset at, double r, int lit, int base, int dark, {Offset light = const Offset(0.4, -0.45)}) => Paint()
  ..shader = Gradient.radial(at + light * r, r * 1.5, [Color(lit), Color(base), Color(dark)], const [0, 0.45, 1]);

Paint sideGradient(double from, double to, List<int> colors) => Paint()
  ..shader = Gradient.linear(
    Offset(from, 0),
    Offset(to, 0),
    [for (final c in colors) Color(c)],
    [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)],
  );

/// Bóng đổ mềm trên mặt đất hoặc mặt nước.
void drawShadow(Canvas canvas, Offset at, double w, double h, double alpha, {int color = 0xFF10200F}) {
  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(1, h / w);
  drawGlow(canvas, Offset.zero, w / 2, color, alpha);
  canvas.restore();
}

/// Bụi cây hoặc tán cây tròn, ghép từ nhiều khối cầu lá.
void drawBush(Canvas canvas, Offset at, double size, {int seed = 1, int lit = 0xFFB9D66E, int base = 0xFF5F9A45, int dark = 0xFF2C5A34}) {
  final random = Random(seed);
  drawShadow(canvas, at + Offset(-size * 0.2, 1), size * 2.6, size * 0.7, 0.5);
  for (var i = 0; i < 16; i++) {
    final up = i / 15;
    final p = at + Offset((random.nextDouble() - 0.5) * size * 1.9 * (1 - up * 0.55), -size * (0.25 + 0.95 * up) + random.nextDouble() * size * 0.2);
    final r = size * (0.3 + random.nextDouble() * 0.16);
    canvas.drawCircle(p, r, ballPaint(p, r, mix(base, lit, 0.35 + up * 0.65), base, dark));
  }
}

/// Mây bông: mật độ theo nhiễu nên mép tơi mềm, đỉnh hứng sáng, đáy ngả [dark].
void drawPuffCloud(Canvas canvas, Offset at, double w, double alpha, {int lit = 0xFFFFFFFF, int dark = 0xFFC9D6E6, int shape = 0}) {
  double density(double x, double y) {
    // Đáy phẳng, đỉnh phồng thành vài cụm
    final crown = 15 + 17 * fbm(x / 21 + shape * 5.3, 1.7) * (1 - pow(x / 62, 2));
    final high = y < 0 ? y / crown : y / 9;
    final body = 1 - sqrt(pow(x / 56, 2) + high * high);
    return body + 1.15 * (fbm(x / 15 + shape * 11, y / 12 + 4) - 0.5);
  }

  canvas
    ..save()
    ..translate(at.dx, at.dy)
    ..scale(w / 100);
  Sprites.draw(canvas, ('cloud', lit, dark, shape, (alpha * 20).round()), (canvas) {
    drawMesh(
      canvas,
      left: -72,
      right: 72,
      top: (_) => -44,
      bottom: (_) => 20,
      cell: 1.6,
      rows: 40,
      color: (x, y, v) {
        final here = density(x, y);
        final light = 0.52 - y / 60 + 0.75 * (here - density(x + 4, y - 6));
        return (mix(dark, lit, light) & 0xFFFFFF) | ((alpha * smooth(0.02, 0.42, here) * 255).round() << 24);
      },
    );
  });
  canvas.restore();
}

/// Mặt trời: lõi rực tan dần vào quầng sáng, kèm tia nắng mềm mép.
void drawSun(Canvas canvas, Offset at, double r, double wave, {int core = 0xFFFFFBE0, int edge = 0xFFFFC45C, int halo = 0xFFFFE7A0, double reach = 250}) {
  final points = <Offset>[], colors = <Color>[], order = <int>[];
  final clear = Color(halo).withValues(alpha: 0);
  for (var i = 0; i < 13; i++) {
    final a = 2 * pi * i / 13 + 0.16 * sin(wave + i * 1.7);
    final half = 0.1 + 0.05 * sin(wave * 2 + i * 2.3);
    final far = reach * (0.75 + 0.25 * sin(i * 2.1 + wave));
    final shine = Color(halo).withValues(alpha: 0.2 + 0.1 * sin(wave * 3 + i * 1.3));
    // Giữa tia sáng, hai mép và ngọn tan dần
    final n = points.length;
    points.add(at);
    colors.add(shine);
    for (final (turn, out, color) in [(-half, 0.45, clear), (0.0, 0.45, shine), (half, 0.45, clear), (-half, 1.0, clear), (0.0, 1.0, clear), (half, 1.0, clear)]) {
      points.add(at + Offset(cos(a + turn), sin(a + turn)) * far * out);
      colors.add(color);
    }
    for (final k in const [0, 1, 2, 0, 2, 3, 1, 4, 5, 1, 5, 2, 2, 5, 6, 2, 6, 3]) {
      order.add(n + k);
    }
  }
  final beams = Vertices(VertexMode.triangles, points, colors: colors, indices: order);
  canvas.drawVertices(beams, BlendMode.modulate, _white);
  beams.dispose();
  drawGlow(canvas, at, r * (4.2 + 0.2 * sin(wave * 3)), halo, 0.6);
  drawGlow(canvas, at, r * (2.3 + 0.1 * sin(wave * 4)), edge, 0.6);
  canvas.drawCircle(
    at,
    r * 1.25,
    Paint()..shader = Gradient.radial(at, r * 1.25, [Color(core), Color(core), Color(edge).withValues(alpha: 0.7), Color(edge).withValues(alpha: 0)], const [0, 0.62, 0.82, 1]),
  );
}

/// Tối nhẹ ở mép để mắt dồn vào giữa cảnh.
void drawVignette(Canvas canvas, int color, double alpha) {
  final c = Color(color);
  canvas.drawRect(
    const Rect.fromLTWH(-20, -20, 415, 340),
    Paint()
      ..shader = Gradient.radial(const Offset(187, 140), 285, [c.withValues(alpha: 0), c.withValues(alpha: 0), c.withValues(alpha: alpha)], const [0, 0.6, 1]),
  );
}

/// Vật ở sát ống kính, nhoè đi vì ngoài vùng nét.
Paint blurPaint(int color, double blur, [double alpha = 1]) => Paint()
  ..color = Color(color).withValues(alpha: alpha)
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

Path leafPath(Offset from, Offset to, double width) {
  final way = to - from, side = Offset(-way.dy, way.dx) / way.distance * width;
  final mid = from + way * 0.45;
  return Path()
    ..moveTo(from.dx, from.dy)
    ..quadraticBezierTo(mid.dx + side.dx, mid.dy + side.dy, to.dx, to.dy)
    ..quadraticBezierTo(mid.dx - side.dx, mid.dy - side.dy, from.dx, from.dy)
    ..close();
}
