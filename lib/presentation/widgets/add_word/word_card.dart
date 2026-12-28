import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/add_word/meaning_suggestions.dart';
import 'package:word_mate/presentation/widgets/add_word/word_pickers.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';

/// Thẻ từ đang soạn: nhập thẳng lên thẻ, thẻ đổi màu theo loại từ.
class WordCard extends StatelessWidget {
  final TextEditingController word;
  final TextEditingController meaning;
  final FocusNode wordFocus;
  final FocusNode meaningFocus;
  final ValueChanged<String> onWordChanged;
  final ValueChanged<String> onMeaningChanged;
  final String? type;

  /// Dòng dưới từ: phiên âm hoặc tình trạng tra từ điển.
  final Widget status;

  /// Bấm vào nghĩa gợi ý: loại từ của nghĩa vừa thêm, null khi bỏ bớt.
  final ValueChanged<String?> onSuggestionPicked;

  /// Phần thêm dưới nghĩa.
  final Widget? extra;

  const WordCard({
    super.key,
    required this.word,
    required this.meaning,
    required this.wordFocus,
    required this.meaningFocus,
    required this.onWordChanged,
    required this.onMeaningChanged,
    required this.onSuggestionPicked,
    required this.type,
    required this.status,
    this.extra,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final tint = type == null ? palette.accent : WordTypePicker.colorOf(type!);
    final radius = BorderRadius.circular(22.r);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(tint.withValues(alpha: 0.26), palette.sheet),
            Color.alphaBlend(tint.withValues(alpha: 0.08), palette.sheet),
          ],
        ),
        border: Border.all(color: tint.withValues(alpha: 0.5), width: 1.2),
        boxShadow: [
          BoxShadow(color: tint.withValues(alpha: 0.18), blurRadius: 18, offset: const Offset(0, 6)),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(right: 10.w, bottom: -18.h, child: _Initial(word: word, color: tint)),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 12.w, 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            WordCardLabel(l10n.wordFieldLabel),
                            WordCardField(
                              controller: word,
                              focusNode: wordFocus,
                              hint: l10n.enterWord,
                              fontSize: 26,
                              isBold: true,
                              textInputAction: TextInputAction.next,
                              onSubmitted: meaningFocus.requestFocus,
                              onChanged: onWordChanged,
                              inputFormatters: const [EnglishWordInputFormatter()],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      ValueListenableBuilder(
                        valueListenable: word,
                        builder: (context, value, _) => CircleIconButton(
                          icon: Icons.volume_up_rounded,
                          tooltip: l10n.listen,
                          onPressed: value.text.trim().isEmpty
                              ? null
                              : () => AudioHelper().playWord(context, word: value.text),
                        ),
                      ),
                    ],
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    alignment: Alignment.topLeft,
                    child: Container(
                      constraints: BoxConstraints(minHeight: 22.h),
                      width: double.infinity,
                      alignment: Alignment.centerLeft,
                      child: status,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: 10.h, bottom: 10.h, right: 4.w),
                    child: Divider(height: 1, color: tint.withValues(alpha: 0.35)),
                  ),
                  WordCardLabel(l10n.meaningFieldLabel),
                  WordCardField(
                    controller: meaning,
                    focusNode: meaningFocus,
                    hint: l10n.meaningHint,
                    fontSize: 18,
                    textInputAction: TextInputAction.done,
                    onSubmitted: meaningFocus.unfocus,
                    onChanged: onMeaningChanged,
                  ),
                  MeaningSuggestions(
                    word: word,
                    meaning: meaning,
                    type: type?.toLowerCase(),
                    onChanged: (text, pickedType) {
                      onMeaningChanged(text);
                      onSuggestionPicked(pickedType);
                    },
                  ),
                  if (extra != null) extra!,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WordCardLabel extends StatelessWidget {
  final String text;

  const WordCardLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Text(
          text,
          style: TextStyle(
            color: context.palette.ink.withValues(alpha: 0.7),
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

/// Ô nhập không viền, nằm thẳng trên thẻ.
class WordCardField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hint;
  final double fontSize;
  final bool isBold;
  final int maxLines;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;
  final ValueChanged<String> onChanged;
  final List<TextInputFormatter>? inputFormatters;

  const WordCardField({
    super.key,
    required this.controller,
    this.focusNode,
    required this.hint,
    required this.fontSize,
    this.isBold = false,
    this.maxLines = 1,
    required this.textInputAction,
    this.onSubmitted,
    required this.onChanged,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final style = TextStyle(
      color: palette.ink,
      fontSize: fontSize.sp,
      fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      minLines: 1,
      maxLines: maxLines,
      textInputAction: textInputAction,
      // Tự chuyển ô nên không để TextField tự bỏ chọn, tránh bàn phím chớp tắt
      onEditingComplete: onSubmitted,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      cursorColor: palette.accentInk,
      style: style,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: style.copyWith(color: palette.ink.withValues(alpha: 0.55), fontWeight: FontWeight.w500),
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(vertical: 7.h),
      ),
    );
  }
}

/// Chữ cái đầu của từ, in chìm ở góc thẻ.
class _Initial extends StatelessWidget {
  final TextEditingController word;
  final Color color;

  const _Initial({required this.word, required this.color});

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: ExcludeSemantics(
          child: ValueListenableBuilder(
            valueListenable: word,
            builder: (context, value, _) {
              final text = value.text.trim();
              final letter = text.isEmpty ? 'Aa' : text.characters.first.toUpperCase();
              return AnimatedSwitcher(
                duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 320),
                transitionBuilder: (child, animation) => ScaleTransition(
                  scale: Tween(begin: 0.6, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack)).animate(animation),
                  child: FadeTransition(opacity: animation, child: child),
                ),
                child: Text(
                  letter,
                  key: ValueKey(letter),
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                    color: color.withValues(alpha: 0.16),
                    fontSize: 120.r,
                    height: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ),
      );
}
