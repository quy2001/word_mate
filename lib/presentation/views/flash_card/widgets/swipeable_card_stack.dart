import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Cho phép nút bấm bên ngoài kích hoạt cùng hiệu ứng vuốt thẻ.
class SwipeCardController {
  void Function({required bool isRight})? _onSwipe;

  void swipe({required bool isRight}) => _onSwipe?.call(isRight: isRight);
}

class SwipeableCardStack extends StatefulWidget {
  final SwipeCardController? controller;
  final Widget card;
  final Widget? nextCard;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;
  final Widget leftOverlay;
  final Widget rightOverlay;

  const SwipeableCardStack({
    super.key,
    this.controller,
    required this.card,
    this.nextCard,
    required this.onSwipeLeft,
    required this.onSwipeRight,
    required this.leftOverlay,
    required this.rightOverlay,
  });

  @override
  State<SwipeableCardStack> createState() => _SwipeableCardStackState();
}

class _SwipeableCardStackState extends State<SwipeableCardStack> with SingleTickerProviderStateMixin {
  /// Kéo quá mức này rồi thả thì thẻ bay đi.
  static const _threshold = 100.0;

  late AnimationController _animationController;
  Animation<Offset>? _offsetAnimation;
  Offset _dragOffset = Offset.zero;
  double _angle = 0;
  Size _screenSize = Size.zero;
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    widget.controller?._onSwipe = _animateOut;
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() {
        if (_offsetAnimation != null) {
          setState(() {
            _dragOffset = _offsetAnimation!.value;
            _angle = 45 * (_dragOffset.dx / _screenSize.width) * pi / 180;
          });
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = MediaQuery.of(context).size;
  }

  @override
  void dispose() {
    // Thẻ mới được tạo trước khi thẻ cũ bị huỷ, nên chỉ gỡ đăng ký của chính mình
    if (widget.controller?._onSwipe == _animateOut) {
      widget.controller?._onSwipe = null;
    }
    _animationController.dispose();
    super.dispose();
  }

  void _onPanStart(DragStartDetails details) {
    if (_isLeaving) return;
    _animationController.stop();
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (_isLeaving) return;
    setState(() {
      final wasPast = _dragOffset.dx.abs() > _threshold;
      _dragOffset += details.delta;
      // Rung nhẹ báo đã kéo đủ xa, thả tay là tính
      if (!wasPast && _dragOffset.dx.abs() > _threshold) HapticFeedback.selectionClick();
      _angle = 45 * (_dragOffset.dx / _screenSize.width) * pi / 180;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_isLeaving) return;
    // Vuốt nhanh thì không cần kéo đủ xa
    final velocity = details.velocity.pixelsPerSecond.dx;
    final isFling = velocity.abs() > 700 && velocity.sign == _dragOffset.dx.sign;
    if (_dragOffset.dx > _threshold || (isFling && velocity > 0)) {
      _animateOut(isRight: true);
    } else if (_dragOffset.dx < -_threshold || (isFling && velocity < 0)) {
      _animateOut(isRight: false);
    } else {
      _snapBack();
    }
  }

  void _animateOut({required bool isRight}) {
    if (_isLeaving) return;
    _isLeaving = true;
    HapticFeedback.lightImpact();
    final endX = isRight ? _screenSize.width * 1.5 : -_screenSize.width * 1.5;
    final endY = _dragOffset.dy + (_dragOffset.dy > 0 ? 100 : -100);

    _offsetAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endX, endY),
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeOut));

    _animationController
      ..duration = const Duration(milliseconds: 300)
      ..reset();
    _animationController.forward().then((_) {
      if (isRight) {
        widget.onSwipeRight();
      } else {
        widget.onSwipeLeft();
      }
    });
  }

  void _snapBack() {
    _offsetAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animationController, curve: const ElasticOutCurve(0.75)));

    _animationController
      ..duration = const Duration(milliseconds: 620)
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final pull = ((_dragOffset.dx.abs() - 12) / (_threshold - 12)).clamp(0.0, 1.0);
    final overlay = IgnorePointer(
      child: Opacity(
        opacity: pull,
        child: pull == 0 ? null : (_dragOffset.dx > 0 ? widget.rightOverlay : widget.leftOverlay),
      ),
    );

    double dragPercent = min(1.0, _dragOffset.distance / 150.0);
    double nextCardScale = 0.95 + (0.05 * dragPercent);
    double nextCardOffsetY = 10.h * (1 - dragPercent);

    return Stack(
      alignment: Alignment.center,
      children: [
        if (widget.nextCard != null)
          Transform.scale(
            scale: nextCardScale,
            child: Transform.translate(
              offset: Offset(0, nextCardOffsetY),
              child: widget.nextCard!,
            ),
          ),
        GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          child: Transform.translate(
            offset: _dragOffset,
            child: Transform.rotate(
              angle: _angle,
              child: Stack(
                children: [
                  widget.card,
                  Positioned.fill(child: overlay),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
