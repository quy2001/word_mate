import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';

/// Cho phép nút bấm bên ngoài kích hoạt cùng hiệu ứng vuốt thẻ.
class SwipeCardController {
  void Function({required bool isRight})? _onSwipe;

  /// Quãng đang kéo so với ngưỡng, để thẻ nghiêng và nút bấm sáng lên theo.
  final pull = ValueNotifier(Offset.zero);

  void dispose() => pull.dispose();

  void swipe({required bool isRight}) => _onSwipe?.call(isRight: isRight);
}

class SwipeableCardStack extends StatefulWidget {
  final SwipeCardController? controller;
  final Widget card;
  final Widget? nextCard;

  /// Thẻ thứ ba, chỉ thấy mép để biết còn cả xấp phía sau.
  final Widget? thirdCard;

  /// Chia bài: cả xấp bay vào từ dưới khi vừa mở phiên.
  final bool dealIn;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;

  const SwipeableCardStack({
    super.key,
    this.controller,
    required this.card,
    this.nextCard,
    this.thirdCard,
    this.dealIn = false,
    required this.onSwipeLeft,
    required this.onSwipeRight,
  });

  @override
  State<SwipeableCardStack> createState() => _SwipeableCardStackState();
}

class _SwipeableCardStackState extends State<SwipeableCardStack> with TickerProviderStateMixin {
  /// Kéo quá mức này rồi thả thì thẻ bay đi.
  static const _threshold = 100.0;

  late final _deal = AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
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
          _reportPull();
        }
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _screenSize = MediaQuery.of(context).size;
    if (_deal.isDismissed) widget.dealIn && !context.reduceMotion ? _deal.forward() : _deal.value = 1;
  }

  @override
  void dispose() {
    // Thẻ mới được tạo trước khi thẻ cũ bị huỷ, nên chỉ gỡ đăng ký của chính mình
    if (widget.controller?._onSwipe == _animateOut) {
      widget.controller?._onSwipe = null;
    }
    _animationController.dispose();
    _deal.dispose();
    super.dispose();
  }

  void _reportPull() => widget.controller?.pull.value = _dragOffset / _threshold;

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
    _reportPull();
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
    // Nhớ được thì thẻ bay vút lên, chưa nhớ thì rơi xuống
    final endY = _dragOffset.dy + _screenSize.height * (isRight ? -0.28 : 0.3);

    _offsetAnimation = Tween<Offset>(
      begin: _dragOffset,
      end: Offset(endX, endY),
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOutCubic));

    _animationController
      ..duration = const Duration(milliseconds: 420)
      ..reset();
    _animationController.forward().then((_) {
      widget.controller?.pull.value = Offset.zero;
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
    double dragPercent = min(1.0, _dragOffset.distance / 150.0);
    final peek = 9.h;

    // Thẻ nằm dưới lùi xuống và nhỏ dần; kéo thẻ trên thì cả xấp tiến lên một bậc
    Widget beneath(Widget card, int depth) {
      final level = depth - dragPercent;
      return Transform.translate(
        offset: Offset(0, peek * level),
        child: Transform.scale(
          scale: 1 - 0.05 * level,
          alignment: Alignment.bottomCenter,
          child: RepaintBoundary(child: card),
        ),
      );
    }

    // Thẻ dưới cùng vào trước, thẻ trên cùng vào sau
    Widget dealt(Widget card, int depth) => AnimatedBuilder(
          animation: _deal,
          child: card,
          builder: (_, child) {
            final wait = 0.16 * (2 - depth);
            final t = Curves.easeOutBack.transform(((_deal.value - wait) / (1 - wait)).clamp(0.0, 1.0));
            return Transform.translate(
              offset: Offset((depth.isEven ? 1 : -1) * 120 * (1 - t), _screenSize.height * 0.9 * (1 - t)),
              child: Transform.rotate(angle: (depth.isEven ? 0.5 : -0.5) * (1 - t), child: child),
            );
          },
        );

    return Padding(
      padding: EdgeInsets.only(bottom: peek * 2),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (widget.thirdCard case final card?) dealt(beneath(card, 2), 2),
          if (widget.nextCard case final card?) dealt(beneath(card, 1), 1),
          dealt(
              GestureDetector(
                onPanStart: _onPanStart,
                onPanUpdate: _onPanUpdate,
                onPanEnd: _onPanEnd,
                child: Transform.translate(
                  offset: _dragOffset,
                  child: Transform.rotate(
                    angle: _angle,
                    child: widget.card,
                  ),
                ),
              ),
              0),
        ],
      ),
    );
  }
}
