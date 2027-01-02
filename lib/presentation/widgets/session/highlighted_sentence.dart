import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/listen_buttons.dart';

/// Câu mẫu có tô đậm từ đang học, kèm bản dịch và nút nghe.
class HighlightedSentence extends StatelessWidget {
  final ExampleSentence sentence;

  final bool showTranslation;

  /// Màu của từ đang học, mặc định là màu nhấn của giao diện.
  final Color? highlight;

  const HighlightedSentence(this.sentence, {super.key, this.showTranslation = true, this.highlight});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (text, start, end) = (sentence.text, sentence.start, sentence.end);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: text.substring(0, start)),
                  TextSpan(
                    text: text.substring(start, end),
                    style: TextStyle(color: highlight ?? palette.accentLink, fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: text.substring(end)),
                ]),
                style: TextStyle(color: palette.ink, fontSize: 16.sp, height: 1.35),
              ),
              if (showTranslation && sentence.translation.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 2.h),
                  child: Text(
                    sentence.translation,
                    style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 14.sp, height: 1.35),
                  ),
                ),
            ],
          ),
        ),
        SentenceListenButtons(text),
      ],
    );
  }
}
