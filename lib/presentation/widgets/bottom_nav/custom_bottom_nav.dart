import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_bloc.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_event.dart';
import 'package:word_mate/presentation/widgets/bottom_nav/bottom_nav_state.dart';
import 'package:word_mate/l10n/app_localizations.dart';

/// Bề ngang mỗi mục, đủ cho nhãn dài nhất ở cỡ chữ thường.
const _itemWidth = 61.0;

class CustomBottomNav extends StatelessWidget {
  const CustomBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<BottomNavBloc, BottomNavState>(
      builder: (context, state) {
        return Container(
          margin: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 20.h),
          constraints: BoxConstraints(maxWidth: ContentWidth.form.w),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30.r),
            child: BackdropFilter(
              // Thanh gần đặc thì không cần làm mờ nền; hiệu ứng này rất tốn khi cảnh chuyển động
              enabled: !context.palette.style.hasScene,
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                height: 70.h,
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                decoration: BoxDecoration(
                  color: context.palette.navBar,
                  borderRadius: BorderRadius.circular(30.r),
                  border: Border.all(
                    color: context.palette.line(0.2),
                    width: 1.w,
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    fit: StackFit.expand,
                    children: [
                      _Marker(left: (box.maxWidth - _itemWidth.w) * state.selectedIndex / 4 + (_itemWidth.w - 20.w) / 2),
                      Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _NavItem(icon: Icons.home_rounded, label: l10n.home, index: 0, currentIndex: state.selectedIndex),
                    _NavItem(icon: Icons.grid_view_rounded, label: l10n.topics, index: 1, currentIndex: state.selectedIndex),
                    SizedBox(width: _itemWidth.w), // Space for FAB overlapping
                    _NavItem(icon: Icons.bar_chart_rounded, label: l10n.navStats, index: 3, currentIndex: state.selectedIndex),
                    _NavItem(icon: Icons.settings_rounded, label: l10n.settings, index: 4, currentIndex: state.selectedIndex),
                  ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Vạch sáng dưới mục đang chọn, trượt theo khi đổi mục.
class _Marker extends StatelessWidget {
  final double left;

  const _Marker({required this.left});

  @override
  Widget build(BuildContext context) => AnimatedPositioned(
        left: left,
        bottom: 7.h,
        width: 20.w,
        height: 4.h,
        duration: Duration(milliseconds: context.reduceMotion ? 0 : 380),
        curve: Curves.easeOutCubic,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.navMark,
            borderRadius: BorderRadius.circular(2.r),
            boxShadow: [
              BoxShadow(color: context.palette.navMark.withValues(alpha: 0.6), blurRadius: 6, spreadRadius: 1),
            ],
          ),
        ),
      );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == currentIndex;
    
    return Semantics(
      button: true,
      selected: isSelected,
      // Máy đặt chữ to: thanh không đủ chỗ, nhấn giữ để xem nhãn cỡ lớn
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: GestureDetector(
      onTap: () {
        if (!isSelected) HapticFeedback.selectionClick();
        context.read<BottomNavBloc>().add(ChangeTabEvent(index));
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: _itemWidth.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.14 : 1,
              duration: Duration(milliseconds: context.reduceMotion ? 0 : 380),
              curve: Curves.easeOutBack,
              child: Icon(
                icon,
                color: isSelected ? context.palette.ink : context.palette.navIcon,
                size: 24.sp,
              ),
            ),
            SizedBox(height: 2.h),
            Flexible(
              child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: isSelected ? context.palette.ink : context.palette.navLabel,
                  fontSize: 12.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              ),
            ),
            // Chỗ của vạch đánh dấu
            SizedBox(height: 8.h),
          ],
        ),
      ),
      ),
      ),
    );
  }
}
