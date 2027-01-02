import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/domain/services/word_details.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(top: 18.h, bottom: 8.h),
        child: Text(
          text,
          style: TextStyle(color: context.palette.ink, fontSize: 14.sp, fontWeight: FontWeight.w600),
        ),
      );
}

/// Năm loại từ trên một hàng, mỗi loại một màu và một biểu tượng.
class WordTypePicker extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelected;

  const WordTypePicker({super.key, required this.selected, required this.onSelected});

  static const _types = {
    'noun': (Icons.category_rounded, Color(0xFF4C8DF5)),
    'verb': (Icons.directions_run_rounded, Color(0xFFEF7350)),
    'adj': (Icons.palette_rounded, Color(0xFFD35FB7)),
    'adv': (Icons.speed_rounded, Color(0xFF22A699)),
    'other': (Icons.more_horiz_rounded, Color(0xFF8A93A8)),
  };

  static String _normalize(String type) => switch (type.trim().toLowerCase()) {
        'adjective' => 'adj',
        'adverb' => 'adv',
        final t => t,
      };

  static Color colorOf(String type) => (_types[_normalize(type)] ?? _types['other']!).$2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = selected == null ? null : _normalize(selected!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l10n.wordType),
        Row(
          children: [
            for (final (i, e) in _types.entries.indexed) ...[
              if (i > 0) SizedBox(width: 6.w),
              Expanded(
                child: _TypeTile(
                  icon: e.value.$1,
                  color: e.value.$2,
                  label: AppUtils.getLocalizedWordType(e.key, l10n),
                  isSelected: current == e.key,
                  onTap: () => onSelected(e.key),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _TypeTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TypeTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Pressable(
          scale: 0.94,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: isSelected ? color.withValues(alpha: 0.24) : palette.fill(0.06),
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: isSelected ? color : palette.line(0.1), width: 1.4),
            ),
            child: Column(
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.15 : 1,
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutBack,
                  child: Icon(icon, color: color, size: 22.r),
                ),
                SizedBox(height: 4.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    style: TextStyle(
                      color: palette.ink.withValues(alpha: isSelected ? 1 : 0.8),
                      fontSize: 12.5.sp,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Các nghĩa trong từ điển, chạm vào một nghĩa để chọn luôn loại từ của nó.
class SenseList extends StatelessWidget {
  final List<WordSense> senses;
  final String? selected;
  final ValueChanged<String> onSelected;

  const SenseList({super.key, required this.senses, required this.selected, required this.onSelected});

  static const _max = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AnimatedSize(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: senses.isEmpty
          ? const SizedBox(width: double.infinity)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(l10n.pickSense),
                for (final sense in senses.take(_max)) _row(context, l10n, sense),
              ],
            ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, WordSense sense) {
    final palette = context.palette;
    final color = WordTypePicker.colorOf(sense.type);
    final isSelected = selected == sense.type;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(sense.type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: EdgeInsets.only(bottom: 6.h),
          constraints: const BoxConstraints(minHeight: 48),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.18) : palette.fill(0.05),
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: isSelected ? color : palette.line(0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 28,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(
                      text: '${AppUtils.getLocalizedWordType(sense.type, l10n)}  ',
                      style: TextStyle(color: palette.ink, fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: sense.definition),
                  ]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: palette.ink.withValues(alpha: 0.85), fontSize: 13.sp),
                ),
              ),
              SizedBox(width: 8.w),
              Icon(
                isSelected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: isSelected ? color : palette.line(0.3),
                size: 20.r,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
