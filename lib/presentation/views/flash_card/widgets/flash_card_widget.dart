import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';

/// Thẻ từ hai mặt, lấp đầy khung chứa.
class FlashCardWidget extends StatefulWidget {
  final Map<String, dynamic> cardData;
  final bool isFlipped;
  final VoidCallback? onFlip;
  final VoidCallback? onPlayAudio;

  const FlashCardWidget({
    super.key,
    required this.cardData,
    this.isFlipped = false,
    this.onFlip,
    this.onPlayAudio,
  });

  @override
  State<FlashCardWidget> createState() => _FlashCardWidgetState();
}

class _FlashCardWidgetState extends State<FlashCardWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _turn = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 460),
      value: widget.isFlipped ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(FlashCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (context.reduceMotion) {
        _controller.value = widget.isFlipped ? 1 : 0;
      } else {
        widget.isFlipped ? _controller.forward() : _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _field(String key) => widget.cardData[key] as String? ?? '';

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onFlip == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onFlip!();
            },
      child: AnimatedBuilder(
        animation: _turn,
        builder: (context, _) {
          final turn = _turn.value;
          final isFront = turn < 0.5;
          // Thẻ nhấc khỏi mặt bàn khi đang lật
          final lift = sin(pi * turn);
          // Mặt sau được xoay thêm nửa vòng để chữ không bị ngược
          final angle = (turn - (isFront ? 0 : 1)) * pi;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle)
              ..scaleByDouble(1 - 0.05 * lift, 1 - 0.05 * lift, 1, 1),
            alignment: Alignment.center,
            child: _buildFace(isFront ? _buildFront(context) : _buildBack(context), turn, lift),
          );
        },
      ),
    );
  }

  Widget _buildFace(Widget child, double turn, double lift) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.palette.flashCard,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: context.palette.line(0.1), width: 1.5),
        boxShadow: [
          if (lift > 0.01)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22 * lift),
              blurRadius: 28 * lift,
              offset: Offset(0, 14 * lift),
            ),
        ],
      ),
      // Vệt sáng lướt qua mặt thẻ theo góc lật
      foregroundDecoration: lift > 0.01
          ? BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              gradient: LinearGradient(
                begin: Alignment(-2.6 + 3.2 * turn, -1),
                end: Alignment(-0.6 + 3.2 * turn, 1),
                colors: [
                  Colors.white.withValues(alpha: 0),
                  Colors.white.withValues(alpha: 0.2 * lift),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            )
          : null,
      child: child,
    );
  }

  Widget _buildSpeaker(AppLocalizations l10n) {
    return CircleIconButton(
      icon: Icons.volume_up_rounded,
      tooltip: l10n.listen,
      onPressed: widget.onPlayAudio,
    );
  }

  Widget _buildFront(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Expanded(
          child: _ScrollableCenter(
            children: [
              Text(
                _field('word'),
                style: TextStyle(
                  color: context.palette.ink,
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              _buildSpeaker(l10n),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        _Hint(l10n.flipHint),
      ],
    );
  }

  Widget _buildBack(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ipa = _field('ipa');
    final type = _field('type');
    final example = _field('example');

    return Column(
      children: [
        Expanded(
          child: _ScrollableCenter(
            children: [
              Text(
                _field('word'),
                style: TextStyle(
                  color: context.palette.ink.withValues(alpha: 0.85),
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              if (ipa.isNotEmpty) ...[
                SizedBox(height: 4.h),
                Text(
                  ipa,
                  style: TextStyle(
                    color: context.palette.positive,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
              SizedBox(height: 12.h),
              _buildSpeaker(l10n),
              SizedBox(height: 20.h),
              if (type.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: context.palette.accentAlt.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    AppUtils.getLocalizedWordType(type, l10n).toUpperCase(),
                    style: TextStyle(
                      color: context.palette.accentSoft,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
              ],
              Text(
                _field('meaning'),
                style: TextStyle(
                  color: context.palette.ink,
                  fontSize: 28.sp,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              if (example.isNotEmpty) ...[
                SizedBox(height: 20.h),
                Text(
                  example,
                  style: TextStyle(
                    color: context.palette.ink.withValues(alpha: 0.7),
                    fontSize: 16.sp,
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: 8.h),
        _Hint(l10n.swipeHint),
      ],
    );
  }
}

/// Căn giữa nội dung, tự cuộn khi nội dung dài hơn thẻ.
class _ScrollableCenter extends StatelessWidget {
  final List<Widget> children;

  const _ScrollableCenter({required this.children});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  final String text;

  const _Hint(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(color: context.palette.ink.withValues(alpha: 0.6), fontSize: 12.sp),
      textAlign: TextAlign.center,
    );
  }
}
