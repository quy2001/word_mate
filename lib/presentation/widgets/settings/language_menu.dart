import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_bloc.dart';
import 'package:word_mate/presentation/views/settings/bloc/locale_event.dart';

/// Lá cờ của ngôn ngữ đang dùng, đặt ở góc phải tiêu đề màn Cài đặt. Chạm vào thì
/// thả xuống danh sách ngôn ngữ kèm tên.
class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key});

  void _onSelected(BuildContext context, String selected) {
    final bloc = context.read<LocaleBloc>();
    if (selected == bloc.state.locale.languageCode) return;
    HapticFeedback.selectionClick();
    bloc.add(ChangeLocaleEvent(Locale(selected)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final languages = [('vi', l10n.vietnamese), ('en', l10n.english)];
    final current = context.select((LocaleBloc bloc) => bloc.state.locale.languageCode);
    final (code, name) = languages.firstWhere((l) => l.$1 == current, orElse: () => languages.first);

    return Theme(
      // Dòng đang chọn đã có nền bo góc riêng, bỏ nền vuông mặc định khi nhấn
      data: Theme.of(context).copyWith(
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: Pressable(
        scale: 0.9,
        child: PopupMenuButton<String>(
          tooltip: l10n.language,
          position: PopupMenuPosition.under,
          offset: Offset(0, 8.h),
          color: Color.alphaBlend(palette.fill(0.04), palette.sheet),
          surfaceTintColor: Colors.transparent,
          elevation: 12,
          shadowColor: Colors.black.withValues(alpha: 0.5),
          clipBehavior: Clip.antiAlias,
          menuPadding: EdgeInsets.all(6.w),
          constraints: BoxConstraints(minWidth: 184.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(color: palette.line(0.12)),
          ),
          borderRadius: BorderRadius.circular(24.r),
          onSelected: (selected) => _onSelected(context, selected),
          itemBuilder: (_) => [
            for (final (value, name) in languages)
              PopupMenuItem(
                value: value,
                height: 48,
                padding: EdgeInsets.zero,
                child: _Option(code: value, name: name, isSelected: value == code),
              ),
          ],
          // Vùng chạm rộng hơn lá cờ cho dễ bấm, cờ vẫn thẳng mép phải của trang
          child: Semantics(
            label: name,
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.centerRight,
              child: _Flag(code, size: 32.w),
            ),
          ),
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  final String code;
  final String name;
  final bool isSelected;

  const _Option({required this.code, required this.name, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: isSelected,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected ? palette.accent.withValues(alpha: 0.16) : null,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            _Flag(code, size: 26.w),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                name,
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 15.sp,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected) ...[
              SizedBox(width: 8.w),
              Icon(Icons.check_circle_rounded, size: 20.sp, color: palette.accentInk),
            ],
          ],
        ),
      ),
    );
  }
}

/// Cờ tròn tự vẽ, để máy nào cũng hiện giống nhau (cờ emoji mỗi máy một kiểu).
class _Flag extends StatelessWidget {
  final String code;
  final double size;

  const _Flag(this.code, {required this.size});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: ClipOval(child: CustomPaint(size: Size.square(size), painter: _FlagPainter(code))),
      );
}

class _FlagPainter extends CustomPainter {
  final String code;

  const _FlagPainter(this.code);

  static Path _star(Offset center, double radius) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final angle = pi * i / 5 - pi / 2;
      final point = center + Offset(cos(angle), sin(angle)) * (i.isEven ? radius : radius * 0.382);
      i == 0 ? path.moveTo(point.dx, point.dy) : path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final page = Offset.zero & size;
    if (code == 'vi') {
      canvas
        ..drawRect(page, Paint()..color = const Color(0xFFDA251D))
        ..drawPath(_star(size.center(Offset.zero), s * 0.31), Paint()..color = const Color(0xFFFFDE00));
      return;
    }
    // Cờ Mỹ giản lược: bớt sọc và sao để còn rõ ở cỡ nhỏ
    canvas.drawRect(page, Paint()..color = Colors.white);
    final red = Paint()..color = const Color(0xFFC8313E);
    for (var i = 0; i < 7; i += 2) {
      canvas.drawRect(Rect.fromLTWH(0, s * i / 7, s, s / 7), red);
    }
    canvas.drawRect(Rect.fromLTWH(0, 0, s * 0.54, s * 4 / 7), Paint()..color = const Color(0xFF3C3B6E));
    final white = Paint()..color = Colors.white;
    for (final (x, y) in const [(0.2, 0.24), (0.38, 0.14), (0.38, 0.34), (0.2, 0.44)]) {
      canvas.drawPath(_star(Offset(s * x, s * y), s * 0.075), white);
    }
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.code != code;
}
