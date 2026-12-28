import 'dart:math';

import 'package:flutter/material.dart';

/// Máy đang bật "giảm chuyển động" thì mọi hiệu ứng trang trí đều bỏ qua.
extension MotionContext on BuildContext {
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

/// Nội dung trượt nhẹ lên và hiện dần khi vừa xuất hiện. Các mục trong danh sách
/// truyền [index] để nối đuôi nhau.
class Entrance extends StatefulWidget {
  final int index;

  /// Tắt với nội dung có lớp làm mờ nền, vì lớp đó không hiện được khi mờ dần.
  final bool fade;
  final Widget child;

  const Entrance({super.key, this.index = 0, this.fade = true, required this.child});

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance> with SingleTickerProviderStateMixin {
  static const _step = 55, _length = 460, _maxSteps = 7;

  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    final int wait = _step * min(widget.index, _maxSteps);
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: wait + _length));
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(wait / (wait + _length), 1, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controller.isDismissed) return;
    // Mục hiện ra do cuộn tới thì có mặt luôn, chờ hiệu ứng sẽ thấy khoảng trống
    final scroll = Scrollable.maybeOf(context)?.position;
    final isScrolled = scroll != null && scroll.hasPixels && scroll.pixels > 0;
    context.reduceMotion || isScrolled ? _controller.value = 1 : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _progress,
        child: widget.child,
        builder: (_, child) {
          final t = _progress.value;
          return Opacity(
            opacity: widget.fade ? t : 1,
            child: Transform(
              alignment: Alignment.topCenter,
              transform: Matrix4.translationValues(0, 26 * (1 - t), 0)
                ..scaleByDouble(0.96 + 0.04 * t, 0.96 + 0.04 * t, 1, 1),
              child: child,
            ),
          );
        },
      );
}

/// Lún nhẹ khi đang nhấn. Chỉ nghe chạm nên không ảnh hưởng nút bên trong.
class Pressable extends StatefulWidget {
  final double scale;
  final Widget child;

  const Pressable({super.key, this.scale = 0.97, required this.child});

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _isDown = false;

  void _set(bool isDown) {
    if (_isDown != isDown) setState(() => _isDown = isDown);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _isDown && !context.reduceMotion ? widget.scale : 1,
          duration: Duration(milliseconds: _isDown ? 90 : 260),
          curve: _isDown ? Curves.easeOut : Curves.easeOutBack,
          child: widget.child,
        ),
      );
}

/// Số chạy dần tới giá trị mới. [format] ghép số vào câu, ví dụ `3/10`.
class CountText extends StatelessWidget {
  final num value;
  final String Function(num value) format;
  final TextStyle style;
  final TextAlign? textAlign;

  const CountText(this.value, {super.key, required this.format, required this.style, this.textAlign});

  CountText.whole(int this.value, {super.key, required this.style, this.textAlign, String suffix = ''})
      : format = ((v) => '${v.round()}$suffix');

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: context.reduceMotion ? value.toDouble() : 0, end: value.toDouble()),
        duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 900),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Text(
          format(v),
          // Trình đọc màn hình chỉ đọc số cuối, không đọc các số đang chạy
          semanticsLabel: format(value),
          textAlign: textAlign,
          // Các chữ số rộng bằng nhau để không bị giật khi chạy
          style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      );
}

/// Giá trị 0–1 chạy dần từ 0, dùng cho vòng tròn, cột và thanh tiến độ.
class GrowTo extends StatelessWidget {
  final double value;
  final int delay;
  final Widget Function(BuildContext context, double value) builder;

  const GrowTo(this.value, {super.key, this.delay = 0, required this.builder});

  @override
  Widget build(BuildContext context) {
    const length = 950;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: context.reduceMotion ? value : 0, end: value),
      duration: context.reduceMotion ? Duration.zero : Duration(milliseconds: length + delay),
      curve: Interval(delay / (length + delay), 1, curve: Curves.easeOutCubic),
      builder: (context, v, _) => builder(context, v),
    );
  }
}
