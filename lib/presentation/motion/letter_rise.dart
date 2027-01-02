import 'dart:math';

import 'package:flutter/material.dart';
import 'package:word_mate/presentation/motion/entrance.dart';

/// Chữ trồi lên từng ký tự từ sau một đường ngang vô hình. Xong hiệu ứng thì là
/// [Text] bình thường; trình đọc màn hình luôn đọc trọn chữ.
class LetterRise extends StatefulWidget {
  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final Duration delay;

  const LetterRise(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.center,
    this.delay = Duration.zero,
  });

  @override
  State<LetterRise> createState() => _LetterRiseState();
}

class _LetterRiseState extends State<LetterRise> with SingleTickerProviderStateMixin {
  static const _length = Duration(milliseconds: 820);
  late final _controller = AnimationController(vsync: this, duration: widget.delay + _length);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_controller.isDismissed) return;
    context.reduceMotion ? _controller.value = 1 : _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    return AnimatedBuilder(
      animation: _controller,
      child: Text(widget.text, style: style, textAlign: widget.textAlign),
      builder: (context, child) {
        if (_controller.isCompleted) return child!;
        final wait = widget.delay.inMilliseconds / _controller.duration!.inMilliseconds;
        return CustomPaint(
          foregroundPainter: _LetterPainter(
            text: widget.text,
            style: style,
            align: widget.textAlign,
            scaler: MediaQuery.textScalerOf(context),
            time: ((_controller.value - wait) / (1 - wait)).clamp(0.0, 1.0),
          ),
          child: Opacity(opacity: 0, alwaysIncludeSemantics: true, child: child),
        );
      },
    );
  }
}

class _LetterPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final TextAlign align;
  final TextScaler scaler;
  final double time;

  const _LetterPainter({
    required this.text,
    required this.style,
    required this.align,
    required this.scaler,
    required this.time,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (time == 0) return;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: align,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(minWidth: size.width, maxWidth: size.width + 0.01);
    final letters = text.characters.toList();
    // Chữ nối đuôi nhau, nhưng dài mấy cũng xong cùng lúc
    final step = min(0.07, 0.45 / max(1, letters.length));
    var at = 0;
    for (final (i, letter) in letters.indexed) {
      final boxes = painter.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + letter.length));
      at += letter.length;
      if (boxes.isEmpty) continue;
      final t = ((time - i * step) / 0.55).clamp(0.0, 1.0);
      if (t == 0) continue;
      final box = boxes.first.toRect();
      canvas
        ..save()
        ..clipRect(box)
        ..translate(0, (1 - Curves.easeOutBack.transform(t)) * box.height);
      painter.paint(canvas, Offset.zero);
      canvas.restore();
    }
    painter.dispose();
  }

  @override
  bool shouldRepaint(_LetterPainter old) => old.time != time || old.text != text || old.style != style;
}
