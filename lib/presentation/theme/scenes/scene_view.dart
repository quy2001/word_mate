import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';

/// Hiện cảnh của một giao diện, lấp đầy khung chứa. Vật thể nở theo tiến độ học,
/// chạm vào cảnh thì có phản hồi.
class SceneView extends StatefulWidget {
  final AppStyle style;
  final int learned;
  final int goal;

  /// Tắt chuyển động khi chỉ xem trước hoặc cảnh đã cuộn khuất.
  final bool animate;

  /// Quãng trang đã cuộn. Lớp xa trôi chậm hơn lớp gần nên cảnh có chiều sâu.
  final ValueListenable<double>? scroll;

  /// Khung thấp hơn cảnh thì cắt bớt: 1 là chỉ cắt phía trên, 0 là chỉ cắt phía dưới.
  final double cropTop;

  /// Tranh thay cho cảnh của [style].
  final SceneArt? art;

  /// Số vật thể đã nở sẵn lúc vừa hiện, phần còn lại mới nở dần. Mặc định từ 0.
  final int? initialLearned;

  /// Độ nghiêng của khung tranh, mỗi chiều khoảng -1 tới 1: lớp gần lệch nhiều hơn
  /// lớp xa.
  final ValueListenable<Offset>? tilt;

  /// Chạm vào cảnh có phản hồi. Tắt khi cái chạm dành cho việc khác.
  final bool isTouchable;

  /// Dùng lại ảnh các lớp đứng yên giữa nhiều khung tranh giống nhau.
  final SceneCache? cache;

  const SceneView({
    this.art,
    this.initialLearned,
    this.tilt,
    this.isTouchable = true,
    this.cache,
    super.key,
    required this.style,
    required this.learned,
    required this.goal,
    this.animate = true,
    this.scroll,
    this.cropTop = 1,
  });

  SceneArt? get _art => art ?? SceneArt.of(style);

  @override
  State<SceneView> createState() => _SceneViewState();
}

/// Theo dõi nhịp vẽ thật để giảm chuyển động trên máy yếu.
@visibleForTesting
class ScenePace {
  static const _window = Duration(milliseconds: 1500);

  /// Dưới khoảng 42 hình/giây thì vẽ một nửa. Khi đó máy kịp vẽ thì nhịp màn hình
  /// phải đều trở lại; vẫn dưới 36 nhịp/giây là quá sức, phải dừng.
  static const _tooSlow = [Duration(milliseconds: 24), Duration(milliseconds: 28)];

  final halfFrame = const Duration(milliseconds: 30);

  int _level = 0;
  int _slowWindows = 0;
  int _ticks = 0;
  Duration _spent = Duration.zero;
  Duration _last = Duration.zero;

  bool get isHalved => _level >= 1;
  bool get isStill => _level >= 2;

  /// Trả về true nếu vừa phải giảm thêm một mức.
  bool tick(Duration elapsed) {
    final gap = elapsed - _last;
    _last = elapsed;
    // Vừa chạy lại, hoặc khựng một lần vì việc khác: không phải do cảnh nặng
    if (isStill || gap <= Duration.zero || gap > const Duration(milliseconds: 120)) return false;
    _ticks++;
    _spent += gap;
    if (_spent < _window) return false;
    final isSlow = _spent ~/ _ticks > _tooSlow[_level];
    _ticks = 0;
    _spent = Duration.zero;
    _slowWindows = isSlow ? _slowWindows + 1 : 0;
    // Chậm liền ba lượt mới tính, để bỏ qua lúc app đang mở
    if (_slowWindows < 3) return false;
    _slowWindows = 0;
    _level++;
    return true;
  }
}

typedef _Touch = ({Offset at, Duration start});

class _SceneViewState extends State<SceneView> with TickerProviderStateMixin {
  static const _loopTime = Duration(seconds: 40);
  static const _touchTime = Duration(milliseconds: 1100);

  /// Màn hình 120 Hz thì vẽ cách một nhịp (60 hình/giây) để đỡ tốn pin. Màn hình
  /// 60 và 90 Hz vẽ đủ mọi nhịp.
  static const _frame = Duration(milliseconds: 10);

  /// Máy không theo kịp thì vẽ 30 hình/giây, vẫn không kịp thì để cảnh đứng yên.
  /// Giữ tới khi tắt app để mở lại trang chủ không phải giật lần nữa.
  static final _pace = ScenePace();

  /// Không ai chạm màn hình chừng này thì vẽ 30 hình/giây để đỡ tốn pin.
  static const _idleAfter = Duration(seconds: 5);

  /// Nghỉ rồi chờ nhịp màn hình kế tiếp: màn 60, 90 hay 120 Hz đều ra 33 ms một hình.
  static const _idleRest = Duration(milliseconds: 27);

  /// Các lớp phóng to một chút để khi trôi lệch nhau không hở mép.
  static const _overscan = 1.045;

  /// Giờ của cảnh, chạy theo nhịp màn hình nên chuyển động đều. [_paused] là phần
  /// đã chạy trước lần dừng gần nhất.
  Duration _now = Duration.zero;
  Duration _paused = Duration.zero;
  late final _ticker = createTicker(_tick);

  /// Giờ của cảnh ở lần chạm màn hình gần nhất.
  Duration _awakeAt = Duration.zero;
  Timer? _rest;
  Size _size = Size.zero;
  final _repaint = ValueNotifier(0);
  final _touches = <_Touch>[];
  late final AnimationController _grow;
  late Animation<double> _bloom;

  int get _goal => max(1, widget.goal);
  int get _slots => min(_goal, SceneArt.maxSlots);
  double get _target => (widget.learned / _goal).clamp(0.0, 1.0) * _slots;
  double get _t => (_now.inMicroseconds / _loopTime.inMicroseconds) % 1;

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    _grow = AnimationController(vsync: this);
    final first = ((widget.initialLearned ?? 0) / _goal).clamp(0.0, 1.0) * _slots;
    _bloom = AlwaysStoppedAnimation(widget.animate ? first : _target);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncLoop();
    if (_bloom.value != _target && !_grow.isAnimating) _growTo(_target);
  }

  @override
  void didUpdateWidget(SceneView old) {
    super.didUpdateWidget(old);
    _syncLoop();
    final isNewScene = old.style != widget.style || old.goal != widget.goal;
    if (isNewScene) _bloom = AlwaysStoppedAnimation(widget.animate ? 0 : _target);
    if (!isNewScene && old.learned == widget.learned) return;
    _growTo(_target);
    // Vừa học thêm từ: hiệu ứng bung ra ngay chỗ bông hoa mới
    if (!isNewScene && widget.learned > old.learned && _target > 0 && _isMoving) {
      final art = widget._art;
      if (art != null) _touch(art.spot(_target.ceil() - 1), delay: const Duration(milliseconds: 500));
    }
  }

  bool get _isMoving => _ticker.isActive;

  void _growTo(double target) {
    if (!widget.animate || context.reduceMotion) {
      _grow.stop();
      setState(() => _bloom = AlwaysStoppedAnimation(target));
      return;
    }
    final from = _bloom.value;
    // Càng nhiều hoa thì nở càng lâu, nhưng không quá 1,6 giây
    _grow.duration = Duration(milliseconds: (700 + 110 * (target - from).abs()).clamp(700, 1600).toInt());
    setState(() => _bloom = Tween(begin: from, end: target)
        .animate(CurvedAnimation(parent: _grow, curve: Curves.easeInOutSine)));
    _grow.forward(from: 0);
  }

  void _onPointer(PointerEvent event) => _wake();

  /// Trở lại vẽ đủ nhịp.
  void _wake() {
    _awakeAt = _now;
    if (_rest == null) return;
    _rest?.cancel();
    _rest = null;
    _ticker.muted = false;
  }

  /// Dừng khi màn hình, khung hay hộp thoại khác che lên hoặc máy bật "giảm chuyển động".
  void _syncLoop() {
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    final run = widget.animate &&
        isOnTop &&
        !_pace.isStill &&
        TickerMode.valuesOf(context).enabled &&
        !context.reduceMotion;
    if (run == _ticker.isActive) return;
    _wake();
    if (run) {
      _ticker.start();
    } else {
      _ticker.stop();
      _paused = _now;
    }
  }

  void _tick(Duration elapsed) {
    final now = _paused + elapsed;
    final isIdle = now - _awakeAt > _idleAfter;
    // Đang cố ý vẽ thưa thì không tính là máy chậm
    if (!isIdle && _pace.tick(elapsed) && _pace.isStill) {
      _touches.clear();
      _syncLoop();
      return;
    }
    if (!isIdle && now > _paused && now - _now < (_pace.isHalved ? _pace.halfFrame : _frame)) return;
    _now = now;
    _touches.removeWhere((touch) => now - touch.start > _touchTime);
    _repaint.value++;
    if (!isIdle) return;
    _ticker.muted = true;
    _rest = Timer(_idleRest, () {
      _rest = null;
      _ticker.muted = false;
    });
  }

  void _touch(Offset at, {Duration delay = Duration.zero}) {
    if (_touches.length > 7) _touches.removeAt(0);
    _touches.add((at: at, start: _now + delay));
  }

  /// Máy quay lướt qua lại: lớp càng gần trôi càng nhiều.
  Offset _pan(double depth) {
    final wave = 2 * pi * _t;
    return Offset(sin(wave * 2), 0.35 * sin(wave * 3)) * depth * _size.width * 0.016;
  }

  void _onTap(TapUpDetails details) {
    final size = _size;
    if (!_isMoving) return;
    HapticFeedback.selectionClick();
    final (scale, shift) = _fitting(size, widget.cropTop);
    final center = size.center(Offset.zero);
    _touch(((details.localPosition - center - _pan(1)) / _overscan + center - shift) / scale);
  }

  void _paintTouches(Canvas canvas, SceneArt art) {
    for (final touch in _touches) {
      final age = (_now - touch.start).inMicroseconds / _touchTime.inMicroseconds;
      if (age > 0 && age < 1) art.paintTouch(canvas, touch.at, age);
    }
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _rest?.cancel();
    _ticker.dispose();
    _grow.dispose();
    _repaint.dispose();
    super.dispose();
  }

  /// [lag] là phần quãng cuộn mà lớp này đi chậm lại, [depth] là độ gần ống kính.
  Widget _layer(double lag, double depth, Widget child) {
    final scroll = widget.scroll;
    final tilt = widget.tilt;
    return AnimatedBuilder(
      animation: Listenable.merge([_repaint, scroll, tilt]),
      child: RepaintBoundary(child: child),
      builder: (_, child) => Transform.translate(
        offset: _pan(depth) + (tilt?.value ?? Offset.zero) * (-_size.width * 0.02 * depth) + Offset(0, max(0, scroll?.value ?? 0) * lag),
        child: Transform.scale(scale: _overscan, child: child),
      ),
    );
  }

  Widget _still(String layer, void Function(Canvas canvas) paint) => _StillLayer(
        key: ValueKey(widget.style),
        id: (widget.style, layer),
        paint: paint,
        cropTop: widget.cropTop,
        cache: widget.cache,
      );

  Widget _moving(Object key, Listenable repaint, void Function(Canvas canvas) paint) => CustomPaint(
        size: Size.infinite,
        painter: _LayerPainter(paint, repaint, (key, widget.cropTop), widget.cropTop),
      );

  @override
  Widget build(BuildContext context) {
    final art = widget._art;
    if (art == null) return const SizedBox.shrink();
    final bloom = _bloom;
    final slots = _slots;
    return ExcludeSemantics(
      child: GestureDetector(
        onTapUp: widget.animate && widget.isTouchable ? _onTap : null,
        child: RepaintBoundary(
          child: ClipRect(
            child: LayoutBuilder(
              builder: (_, box) {
                _size = box.biggest;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _layer(0.5, 0.15, _still('far', art.paintFar)),
                    _layer(0.42, 0.3, _moving(widget.style, _repaint, (canvas) => art.paintMotion(canvas, _t))),
                    _layer(0.2, 1, _still('near', art.paintNear)),
                    _layer(
                      0.2,
                      1,
                      _moving((widget.style, slots, bloom), Listenable.merge([_repaint, bloom]), (canvas) {
                        art.paintOver(canvas, _t, slots, bloom.value);
                        _paintTouches(canvas, art);
                      }),
                    ),
                    _layer(0, 2.2, _still('front', art.paintFront)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Trọn cảnh đứng yên thành một ảnh, dùng cho tranh nằm dưới hoặc chỉ xem lướt.
class SceneStill extends StatelessWidget {
  final AppStyle style;
  final SceneArt art;
  final int learned;
  final int goal;
  final SceneCache? cache;

  const SceneStill({super.key, required this.style, required this.art, this.learned = 0, this.goal = 1, this.cache});

  @override
  Widget build(BuildContext context) {
    final slots = min(max(1, goal), SceneArt.maxSlots);
    final bloom = (learned / max(1, goal)).clamp(0.0, 1.0) * slots;
    return ExcludeSemantics(
      child: ClipRect(
        child: Transform.scale(
          scale: _SceneViewState._overscan,
          child: _StillLayer(
            key: ValueKey((style, learned, goal)),
            id: (style, 'all', learned, goal),
            paint: (canvas) => art.paintAll(canvas, 0, slots, bloom),
            cropTop: 1,
            cache: cache,
          ),
        ),
      ),
    );
  }
}

/// Giữ ảnh các lớp đứng yên đã vẽ. Nơi tạo ra phải gọi [dispose].
class SceneCache {
  static const _limit = 10;

  final _images = <Object, ui.Image>{};
  bool _isDisposed = false;

  ui.Image? _take(Object key) {
    final image = _images.remove(key);
    if (image == null) return null;
    // Vừa dùng thì xếp cuối, ảnh lâu không dùng bị bỏ trước
    _images[key] = image;
    return image.clone();
  }

  void _put(Object key, ui.Image image) {
    if (_isDisposed) return;
    _images.remove(key)?.dispose();
    _images[key] = image.clone();
    if (_images.length > _limit) _images.remove(_images.keys.first)?.dispose();
  }

  void dispose() {
    _isDisposed = true;
    for (final image in _images.values) {
      image.dispose();
    }
    _images.clear();
  }
}

/// Lớp đứng yên: vẽ một lần ra ảnh rồi chỉ dịch chuyển ảnh đó. Cảnh có hàng
/// nghìn chi tiết, vẽ lại từng khung hình thì máy yếu không kịp.
class _StillLayer extends StatefulWidget {
  final void Function(Canvas canvas) paint;
  final double cropTop;

  /// Tên của lớp, để tìm trong [cache].
  final Object id;
  final SceneCache? cache;

  const _StillLayer({super.key, required this.id, required this.paint, required this.cropTop, this.cache});

  @override
  State<_StillLayer> createState() => _StillLayerState();
}

class _StillLayerState extends State<_StillLayer> {
  ui.Image? _image;
  Object? _key;

  /// Phần vẽ dư quanh khung, vì các lớp trôi lệch nhau.
  static double _bleed(Size size) => size.width * 0.05;

  Future<void> _render(Size size, double density) async {
    final key = (widget.id, size, density, widget.cropTop);
    if (key == _key || size.isEmpty) return;
    _key = key;
    if (widget.cache?._take(key) case final ready?) {
      _image?.dispose();
      _image = ready;
      return;
    }
    final frame = (Offset.zero & size).inflate(_bleed(size));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)
      ..scale(density)
      ..translate(-frame.left, -frame.top);
    _LayerPainter(widget.paint, null, key, widget.cropTop).paint(canvas, size);
    final picture = recorder.endRecording();
    try {
      final image = await picture.toImage((frame.width * density).ceil(), (frame.height * density).ceil());
      widget.cache?._put(key, image);
      if (!mounted || key != _key) return image.dispose();
      setState(() {
        _image?.dispose();
        _image = image;
      });
    } catch (e) {
      // Vẫn hiện được bằng cách vẽ trực tiếp
      debugPrint('Scene layer error: $e');
    } finally {
      picture.dispose();
    }
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final density = min(3.0, MediaQuery.devicePixelRatioOf(context));
    return LayoutBuilder(
      builder: (_, box) {
        final size = box.biggest;
        _render(size, density);
        final image = _image;
        return CustomPaint(
          size: Size.infinite,
          painter: image == null
              ? _LayerPainter(widget.paint, null, (size, widget.cropTop), widget.cropTop)
              : _ImagePainter(image, _bleed(size)),
        );
      },
    );
  }
}

class _ImagePainter extends CustomPainter {
  final ui.Image image;
  final double bleed;

  const _ImagePainter(this.image, this.bleed);

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        (Offset.zero & size).inflate(bleed),
        Paint()..filterQuality = FilterQuality.medium,
      );

  @override
  bool shouldRepaint(_ImagePainter old) => old.image != image;
}

(double, Offset) _fitting(Size size, double cropTop) {
  final scale = max(size.width / SceneArt.width, size.height / SceneArt.height);
  return (scale, Offset((size.width - SceneArt.width * scale) / 2, (size.height - SceneArt.height * scale) * cropTop));
}

class _LayerPainter extends CustomPainter {
  final void Function(Canvas canvas) _paint;

  /// Đổi khi nội dung của lớp đổi.
  final Object _key;
  final double _cropTop;

  _LayerPainter(this._paint, Listenable? repaint, this._key, this._cropTop) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    final (scale, shift) = _fitting(size, _cropTop);
    canvas
      ..translate(shift.dx, shift.dy)
      ..scale(scale);
    _paint(canvas);
  }

  @override
  bool shouldRepaint(_LayerPainter old) => old._key != _key;
}
