import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/domain/services/word_details.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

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
        _SectionTitle(l10n.wordType),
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
                _SectionTitle(l10n.pickSense),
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

/// Chọn chủ đề. Có [onCreate] thì thêm được chủ đề mới ngay tại đây.
class TopicPicker extends StatelessWidget {
  final List<Map<String, dynamic>> topics;
  final int? selected;
  final ValueChanged<int> onSelected;
  final ValueChanged<String>? onCreate;

  const TopicPicker({
    super.key,
    required this.topics,
    required this.selected,
    required this.onSelected,
    this.onCreate,
  });

  static String _emoji(String name, AppLocalizations l10n) {
    if (name == l10n.topicCommunication) return '💬';
    if (name == l10n.topicDailyLife) return '🏡';
    if (name == l10n.topicWork) return '💼';
    if (name == l10n.topicTravel) return '✈️';
    if (name == l10n.topicAcademic) return '🎓';
    return name == l10n.otherTopic ? '📦' : '🏷️';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.topics),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final topic in topics) _topicChip(l10n, topic),
            if (onCreate != null)
              _Chip(
                leading: Icon(Icons.add_rounded, color: context.palette.accentLink, size: 18.sp),
                label: l10n.newLabel,
                color: context.palette.accentLink,
                onTap: () => _showNewTopicDialog(context),
              ),
          ],
        ),
      ],
    );
  }

  Widget _topicChip(AppLocalizations l10n, Map<String, dynamic> topic) {
    final id = topic['topic_id'] as int;
    final name = AppUtils.getLocalizedTopicName(topicId: id, rawName: topic['name'] as String, l10n: l10n);
    return _Chip(
      leading: ExcludeSemantics(child: Text(_emoji(name, l10n), style: TextStyle(fontSize: 14.sp))),
      label: name,
      isSelected: selected == id,
      onTap: () => onSelected(id),
    );
  }

  Future<void> _showNewTopicDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    var name = '';
    final created = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        void submit() {
          if (name.trim().isNotEmpty) Navigator.of(dialogContext).pop(true);
        }

        return AlertDialog(
          scrollable: true,
          backgroundColor: palette.sheet,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
            side: BorderSide(color: palette.line(0.18), width: 1.2),
          ),
          title: Text(l10n.newTopic, style: TextStyle(color: palette.ink, fontSize: 18.sp)),
          content: TextField(
            autofocus: true,
            onChanged: (v) => name = v,
            onSubmitted: (_) => submit(),
            style: TextStyle(color: palette.ink, fontSize: 16.sp),
            decoration: InputDecoration(
              hintText: l10n.topicNameHint2,
              hintStyle: TextStyle(color: palette.ink.withValues(alpha: 0.65)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.line(0.2))),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.accent)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel, style: TextStyle(color: palette.ink.withValues(alpha: 0.7))),
            ),
            TextButton(
              onPressed: submit,
              child: Text(l10n.add, style: TextStyle(color: palette.accentInk, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
    if (created == true && context.mounted) onCreate!(name);
  }
}

class _Chip extends StatelessWidget {
  final Widget leading;
  final String label;
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _Chip({
    required this.leading,
    required this.label,
    this.color,
    this.isSelected = false,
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
          scale: 0.95,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minHeight: 40),
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? palette.accent.withValues(alpha: 0.28) : palette.fill(0.06),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: isSelected ? palette.accentInk : (color?.withValues(alpha: 0.5) ?? palette.line(0.1)),
                width: 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                leading,
                SizedBox(width: 6.w),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color ?? palette.ink.withValues(alpha: isSelected ? 1 : 0.85),
                      fontSize: 13.5.sp,
                      fontWeight: isSelected || color != null ? FontWeight.w600 : FontWeight.w500,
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
