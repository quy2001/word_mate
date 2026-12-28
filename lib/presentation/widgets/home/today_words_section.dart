import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';

enum _Filter { all, todo, done }

/// Lưới từ của hôm nay: từ cần học trước, từ đã học xong sau.
class TodayWordsSection extends StatefulWidget {
  final List<Map<String, dynamic>> todoWords;
  final int todoCount;
  final List<Map<String, dynamic>> doneWords;
  final int doneCount;
  final int laterNewWords;
  final VoidCallback onStart;
  final VoidCallback onLearnMore;
  final VoidCallback onAddWord;
  final ValueChanged<int> onOpenWord;

  const TodayWordsSection({
    super.key,
    required this.todoWords,
    required this.todoCount,
    required this.doneWords,
    required this.doneCount,
    required this.laterNewWords,
    required this.onStart,
    required this.onLearnMore,
    required this.onAddWord,
    required this.onOpenWord,
  });

  @override
  State<TodayWordsSection> createState() => _TodayWordsSectionState();
}

class _TodayWordsSectionState extends State<TodayWordsSection> {
  static const _maxCards = 6;
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = {
      _Filter.all: widget.todoCount + widget.doneCount,
      _Filter.todo: widget.todoCount,
      _Filter.done: widget.doneCount,
    };
    final cards = [
      if (_filter != _Filter.done)
        for (final w in widget.todoWords) (word: w, done: false),
      if (_filter != _Filter.todo)
        for (final w in widget.doneWords) (word: w, done: true),
    ].take(_maxCards).toList();
    final more = counts[_filter]! - cards.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: [
                  for (final (filter, label) in [
                    (_Filter.all, l10n.filterAll),
                    (_Filter.todo, l10n.filterTodo),
                    (_Filter.done, l10n.filterDone),
                  ])
                    _FilterChip(
                      label: label,
                      count: counts[filter]!,
                      isSelected: filter == _filter,
                      onTap: () => setState(() => _filter = filter),
                    ),
                ],
              ),
            ),
            CircleIconButton(icon: Icons.add_rounded, tooltip: l10n.newWord, onPressed: widget.onAddWord),
          ],
        ),
        SizedBox(height: 14.h),
        if (cards.isEmpty)
          HomeCard(
            child: Text(
              switch (_filter) {
                _Filter.all => l10n.noWordsToday,
                _Filter.todo => l10n.noTodoWords,
                _Filter.done => l10n.noDoneWords,
              },
              textAlign: TextAlign.center,
              style: HomeCard.noteStyle(context).copyWith(fontSize: 14.sp),
            ),
          ),
        for (var i = 0; i < cards.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final j in [i, i + 1]) ...[
                    if (j > i) SizedBox(width: 12.w),
                    Expanded(
                      child: j < cards.length
                          ? _WordTile(
                              card: cards[j].word,
                              done: cards[j].done,
                              onTap: () => widget.onOpenWord(cards[j].word['card_id'] as int),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (more > 0)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Text(l10n.moreWords(more), style: HomeCard.noteStyle(context)),
          ),
        if (widget.todoCount > 0)
          HomePrimaryButton(
            label: l10n.startReview,
            icon: Icons.play_arrow_rounded,
            onPressed: widget.onStart,
          )
        else if (widget.laterNewWords > 0)
          HomePrimaryButton(
            label: l10n.learnMoreNew,
            icon: Icons.add_circle_outline_rounded,
            onPressed: widget.onLearnMore,
          ),
        if (widget.laterNewWords > 0) ...[
          SizedBox(height: 10.h),
          Text(l10n.newWordsLater(widget.laterNewWords), style: HomeCard.noteStyle(context)),
        ],
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Chip đang chọn đảo màu chữ và nền, như trong bản mẫu
    final color = !isSelected ? palette.ink : (palette.isDark ? palette.onAccent : palette.sheet);
    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: !isSelected
            ? palette.card(0.08)
            : (palette.isDark ? palette.accentStrong : palette.ink),
        borderRadius: BorderRadius.circular(22.r),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: BoxConstraints(minHeight: 44.h),
            padding: EdgeInsets.symmetric(horizontal: 13.w),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: TextStyle(color: color, fontSize: 13.5.sp, fontWeight: FontWeight.w600)),
                SizedBox(width: 6.w),
                Text('$count', style: TextStyle(color: color.withValues(alpha: 0.75), fontSize: 13.sp)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WordTile extends StatelessWidget {
  static const _tints = [Color(0xFFF0A868), Color(0xFFB79AE8), Color(0xFF7DBBCB), Color(0xFFEE94AC), Color(0xFF9CC58A)];

  final Map<String, dynamic> card;
  final bool done;
  final VoidCallback onTap;

  const _WordTile({required this.card, required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final word = card['word'] as String? ?? '';
    final streak = card['streak'] as int? ?? 0;
    final isNew = (card['interval_days'] as int? ?? 0) == 0;
    final tint = _tints[(card['card_id'] as int) % _tints.length];
    final status = done ? l10n.wordDone : (isNew ? l10n.wordNew : l10n.wordDue);

    return Material(
      color: Color.alphaBlend(
        tint.withValues(alpha: done ? (palette.isDark ? 0.34 : 0.5) : 0.1),
        palette.card(0.08),
      ),
      borderRadius: BorderRadius.circular(22.r),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: 132.h),
          padding: EdgeInsets.fromLTRB(14.w, 8.h, 6.w, 14.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 28.w,
                    height: 28.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? palette.accentStrong : null,
                      border: done ? null : Border.all(color: palette.line(0.3), width: 1.5),
                    ),
                    child: Icon(
                      done ? Icons.check_rounded : (isNew ? Icons.eco_outlined : Icons.replay_rounded),
                      color: done ? palette.onAccent : palette.ink.withValues(alpha: 0.7),
                      size: 16.sp,
                    ),
                  ),
                  if (streak > 0) ...[
                    SizedBox(width: 8.w),
                    Icon(Icons.local_fire_department_outlined, color: palette.ink.withValues(alpha: 0.7), size: 16.sp),
                    Text('$streak', style: TextStyle(color: palette.ink.withValues(alpha: 0.8), fontSize: 13.sp)),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.volume_up_rounded, color: palette.ink.withValues(alpha: 0.75), size: 20.sp),
                    tooltip: l10n.listen,
                    onPressed: () => AudioHelper()
                        .playWord(context, word: word),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          word,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: palette.ink, fontSize: 16.sp, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: 2.h),
                        Text(status, style: TextStyle(color: palette.ink.withValues(alpha: 0.75), fontSize: 13.sp)),
                      ],
                    ),
                  ),
                  ExcludeSemantics(
                    child: SizedBox(
                      width: 38.w,
                      height: 38.w,
                      child: CustomPaint(painter: _SproutPainter(tint, open: done)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mầm cây cho từ chưa học, bông hoa cho từ đã xong.
class _SproutPainter extends CustomPainter {
  final Color color;
  final bool open;

  const _SproutPainter(this.color, {required this.open});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 38);
    if (open) {
      canvas.drawCircle(const Offset(19, 19), 17, fillPaint(0xFF5BA06A));
      drawBlossom(canvas, const Offset(19, 19), 16, 8, fillPaint(0xFFFFFFFF), fillPaint(0xFFF2BE4B));
      return;
    }
    const top = Offset(19, 14);
    canvas.drawLine(const Offset(19, 36), top, strokePaint(0xFF5C9460, 2));
    for (final side in const [-1.0, 1.0]) {
      canvas
        ..save()
        ..translate(19, 32)
        ..rotate(side * 0.9)
        ..drawOval(const Rect.fromLTWH(-3.5, -14, 7, 14), fillPaint(0xFF74AD74))
        ..restore();
    }
    canvas.drawOval(Rect.fromCenter(center: top, width: 9, height: 13), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SproutPainter old) => old.color != color || old.open != open;
}
