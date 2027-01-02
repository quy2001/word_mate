import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';

/// Biểu tượng của nút nghe chậm, dùng chung toàn app.
const IconData slowListenIcon = CupertinoIcons.tortoise_fill;

/// Cặp nút nghe thường và nghe chậm cho một từ.
class ListenButtons extends StatelessWidget {
  final String text;

  /// Xếp dọc ở chỗ hẹp để không lấn phần chữ của từ.
  final Axis direction;

  const ListenButtons(this.text, {super.key, this.direction = Axis.horizontal});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Flex(
      direction: direction,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        CircleIconButton(
          icon: Icons.volume_up_rounded,
          tooltip: l10n.listen,
          onPressed: () => AudioHelper().playWord(context, word: text),
        ),
        CircleIconButton(
          icon: slowListenIcon,
          tooltip: l10n.listenSlowly,
          onPressed: () => AudioHelper().playWord(context, word: text, isSlow: true),
        ),
      ],
    );
  }
}

/// Cặp nút nghe thường và nghe chậm cho một câu, không có nền để đỡ rối.
class SentenceListenButtons extends StatelessWidget {
  final String text;

  const SentenceListenButtons(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = context.palette.ink.withValues(alpha: 0.7);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.listenSentence,
          visualDensity: VisualDensity.compact,
          icon: Icon(Icons.volume_up_rounded, color: color, size: 20.sp),
          onPressed: () => AudioHelper().playWord(context, word: text),
        ),
        IconButton(
          tooltip: l10n.listenSentenceSlowly,
          visualDensity: VisualDensity.compact,
          icon: Icon(slowListenIcon, color: color, size: 20.sp),
          onPressed: () => AudioHelper().playWord(context, word: text, isSlow: true),
        ),
      ],
    );
  }
}
