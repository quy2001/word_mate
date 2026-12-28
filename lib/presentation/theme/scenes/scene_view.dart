import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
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

  const SceneView({
    super.key,
    required this.style,
    required this.learned,
    required this.goal,
    this.animate = true,
    this.scroll,
    this.cropTop = 1,
  });

  @override
  State<SceneView> createState() => _SceneViewState();
}

typedef _Touch = ({Offset at, Duration start});

class _SceneViewState extends State<SceneView> with TickerProviderStateMixin {
  static const _loopTime = Duration(seconds: 40);
  static const _touchTime = Duration(milliseconds: 1100);

  /// Cảnh trôi chậm nên 30 hình/giây là đủ mượt, đỡ tốn pin hơn 60. Riêng lúc hoa
  /// nở và lúc chạm thì chạy theo tốc độ của màn hình.
  static const _frame = Duration(milliseconds: 33);

  final _clock = Stopwatch();
  final _repaint = ValueNotifier(0);
  final _touches = <_Touch>[];
  late final _touchTicker = createTicker((_) => _tickTouches());
  late final AnimationController _grow;
  late Animation<double> _bloom;
  Timer? _timer;

  int get _goal => max(1, widget.goal);
  int get _slots => min(_goal, SceneArt.maxSlots);
  double get _target => (widget.learned / _goal).clamp(0.0, 1.0) * _slots;
  double get _t => (_clock.elapsedMicroseconds / _loopTime.inMicroseconds) % 1;

  @override
  void initState() {
    super.initState();
    _grow = AnimationController(vsync: this);
    _bloom = AlwaysStoppedAnimation(widget.animate ? 0 : _target);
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
      final art = SceneArt.of(widget.style);
      if (art != null) _touch(art.spot(_target.ceil() - 1), delay: const Duration(milliseconds: 500));
    }
  }

  bool get _isMoving => _timer != null;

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

  /// Dừng khi màn hình khác che lên hoặc máy bật "giảm chuyển động".
  void _syncLoop() {
    final run = widget.animate && TickerMode.valuesOf(context).enabled && !context.reduceMotion;
    if (!run) {
      _timer?.cancel();
      _timer = null;
      _clock.stop();
    } else if (_timer == null) {
      _clock.start();
      _timer = Timer.periodic(_frame, (_) => _repaint.value++);
    }
  }

  void _touch(Offset at, {Duration delay = Duration.zero}) {
    if (_touches.length > 7) _touches.removeAt(0);
    _touches.add((at: at, start: _clock.elapsed + delay));
    if (!_touchTicker.isActive) _touchTicker.start();
  }

  void _tickTouches() {
    _touches.removeWhere((touch) => _clock.elapsed - touch.start > _touchTime);
    if (_touches.isEmpty) _touchTicker.stop();
    _repaint.value++;
  }

  void _onTap(TapUpDetails details) {
    final size = context.size;
    if (!_isMoving || size == null) return;
    HapticFeedback.selectionClick();
    final (scale, shift) = _fitting(size, widget.cropTop);
    _touch((details.localPosition - shift) / scale);
  }

  void _paintTouches(Canvas canvas, SceneArt art) {
    for (final touch in _touches) {
      final age = (_clock.elapsed - touch.start).inMicroseconds / _touchTime.inMicroseconds;
      if (age > 0 && age < 1) art.paintTouch(canvas, touch.at, age);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _touchTicker.dispose();
    _grow.dispose();
    _repaint.dispose();
    super.dispose();
  }

  /// [depth] là phần quãng cuộn mà lớp này đi chậm lại.
  Widget _layer(double depth, Listenable? repaint, void Function(Canvas canvas) paint, Object key) {
    final layer = RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: _LayerPainter(paint, repaint, (key, widget.cropTop), widget.cropTop)),
    );
    final scroll = widget.scroll;
    if (scroll == null) return layer;
    return ValueListenableBuilder(
      valueListenable: scroll,
      child: layer,
      builder: (_, offset, child) => Transform.translate(offset: Offset(0, max(0, offset) * depth), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final art = SceneArt.of(widget.style);
    if (art == null) return const SizedBox.shrink();
    final bloom = _bloom;
    final slots = _slots;
    final key = (widget.style, slots, bloom);
    return ExcludeSemantics(
      child: GestureDetector(
        onTapUp: widget.animate ? _onTap : null,
        child: RepaintBoundary(
          child: ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                _layer(0.5, null, art.paintFar, widget.style),
                _layer(0.42, _repaint, (canvas) => art.paintMotion(canvas, _t), widget.style),
                _layer(0.2, bloom, (canvas) => art.paintNear(canvas, slots, bloom.value), key),
                _layer(0.2, Listenable.merge([_repaint, bloom]), (canvas) {
                  art.paintOver(canvas, _t, slots, bloom.value);
                  _paintTouches(canvas, art);
                }, key),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
