import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/listen_buttons.dart';
import 'package:word_mate/domain/services/exercise_builder.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/practice/practice_cubit.dart';
import 'package:word_mate/presentation/views/practice/widgets/arrange_board.dart';
import 'package:word_mate/presentation/views/practice/widgets/choice_tile.dart';
import 'package:word_mate/presentation/widgets/session/answer_field.dart';
import 'package:word_mate/presentation/widgets/session/highlighted_sentence.dart';
import 'package:word_mate/presentation/widgets/session/session_body.dart';
import 'package:word_mate/presentation/widgets/session/session_widgets.dart';
import 'package:word_mate/presentation/widgets/session/word_prompt_card.dart';

/// Một câu bài tập: đề bài, chỗ trả lời, và lời giải sau khi trả lời.
class ExerciseView extends StatefulWidget {
  final PracticeState state;

  const ExerciseView({super.key, required this.state});

  @override
  State<ExerciseView> createState() => _ExerciseViewState();
}

class _ExerciseViewState extends State<ExerciseView> {
  final _text = TextEditingController();

  /// Bài xếp câu: thứ tự các chữ đã chọn.
  List<int> _picked = const [];

  Exercise get _exercise => widget.state.current;

  @override
  void initState() {
    super.initState();
    if (_exercise.kind == ExerciseKind.listen || _exercise.kind == ExerciseKind.introduce) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _play());
    }
  }

  @override
  void didUpdateWidget(ExerciseView old) {
    super.didUpdateWidget(old);
    if (!old.state.isAnswered && widget.state.isAnswered) {
      FocusManager.instance.primaryFocus?.unfocus();
      widget.state.isCorrect ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Báo ngay trong đề bài, vì thông báo nổi sẽ che mất nút ở chân màn hình.
  bool _isMute = false;

  Future<void> _play({bool isSlow = false}) async {
    final isHeard = await AudioHelper().play(_exercise.word.word, isSlow: isSlow);
    if (mounted && _isMute == isHeard) setState(() => _isMute = !isHeard);
  }

  void _submitText() {
    if (_text.text.trim().isNotEmpty) context.read<PracticeCubit>().answer(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = switch (_exercise.kind) {
      ExerciseKind.introduce => l10n.askIntroduce,
      ExerciseKind.meaningChoice => l10n.askMeaning,
      ExerciseKind.wordChoice => l10n.askWord,
      ExerciseKind.cloze => l10n.askCloze,
      ExerciseKind.listen => l10n.askListen,
      ExerciseKind.typeWord => l10n.askType,
      ExerciseKind.arrange => l10n.askArrange,
    };
    return SessionBody(
      footer: _footer(l10n),
      children: [
        Text(
          title,
          style: TextStyle(color: context.palette.ink, fontSize: 18.sp, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 12.h),
        Entrance(child: _prompt(l10n)),
        SizedBox(height: 16.h),
        ..._answers(l10n),
      ],
    );
  }

  Widget _prompt(AppLocalizations l10n) {
    final palette = context.palette;
    final word = _exercise.word;
    final sentence = _exercise.sentence;
    final note = TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 15.sp, height: 1.35);
    final big = TextStyle(color: palette.ink, fontSize: 21.sp, fontWeight: FontWeight.w700, height: 1.3);
    switch (_exercise.kind) {
      case ExerciseKind.introduce:
        return WordPromptCard(word: word, showMeaning: true);
      case ExerciseKind.meaningChoice:
        return WordPromptCard(word: word);
      case ExerciseKind.wordChoice:
        return PromptCard(child: Text(word.meaning, style: big));
      case ExerciseKind.cloze:
        return PromptCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: sentence!.text.substring(0, sentence.start)),
                  TextSpan(
                    text: widget.state.isAnswered ? sentence.usedForm : '_____',
                    style: TextStyle(color: palette.accentLink),
                  ),
                  TextSpan(text: sentence.text.substring(sentence.end)),
                ]),
                style: big.copyWith(fontSize: 19.sp),
              ),
              SizedBox(height: 8.h),
              Text(sentence.translation.isEmpty ? word.meaning : sentence.translation, style: note),
            ],
          ),
        );
      case ExerciseKind.arrange:
        return PromptCard(child: Text(sentence!.translation, style: big.copyWith(fontSize: 19.sp)));
      case ExerciseKind.typeWord:
        return PromptCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(word.meaning, style: big),
              SizedBox(height: 8.h),
              // Phân biệt với các từ đồng nghĩa
              Text(l10n.startsWithHint(word.word.characters.first, word.word.replaceAll(RegExp('[^A-Za-z]'), '').length), style: note),
            ],
          ),
        );
      case ExerciseKind.listen:
        return PromptCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 16.w,
                children: [
                  Pressable(
                    child: IconButton.filled(
                      tooltip: l10n.listen,
                      onPressed: _play,
                      iconSize: 36.sp,
                      padding: EdgeInsets.all(18.w),
                      style: IconButton.styleFrom(
                        backgroundColor: palette.accentStrong,
                        foregroundColor: palette.onAccent,
                      ),
                      icon: const Icon(Icons.volume_up_rounded),
                    ),
                  ),
                  CircleIconButton(
                    icon: slowListenIcon,
                    tooltip: l10n.listenSlowly,
                    onPressed: () => _play(isSlow: true),
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Text(word.meaning, textAlign: TextAlign.center, style: note),
              if (_isMute)
                Padding(
                  padding: EdgeInsets.only(top: 8.h),
                  child: Text(
                    l10n.cannotPlayAudio,
                    textAlign: TextAlign.center,
                    style: note.copyWith(color: palette.warning, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        );
    }
  }

  List<Widget> _answers(AppLocalizations l10n) {
    final state = widget.state;
    final cubit = context.read<PracticeCubit>();
    switch (_exercise.kind) {
      case ExerciseKind.introduce:
        return [
          if (_exercise.sentence case final sentence?)
            HighlightedSentence(sentence)
          else if (_exercise.word.example.isNotEmpty)
            Text(
              _exercise.word.example,
              style: TextStyle(color: context.palette.ink.withValues(alpha: 0.8), fontSize: 15.sp, height: 1.4),
            ),
        ];
      case ExerciseKind.meaningChoice || ExerciseKind.wordChoice || ExerciseKind.cloze:
        return [
          for (final (i, option) in _exercise.options.indexed)
            Entrance(
              index: i + 1,
              child: Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: ChoiceTile(
                  text: option,
                  mark: !state.isAnswered
                      ? ChoiceMark.none
                      : option == _exercise.answer
                          ? ChoiceMark.right
                          : option == state.given
                              ? ChoiceMark.wrong
                              : ChoiceMark.faded,
                  onTap: state.isAnswered ? null : () => cubit.answer(option),
                ),
              ),
            ),
        ];
      case ExerciseKind.arrange:
        return [
          ArrangeBoard(
            words: _exercise.options,
            picked: _picked,
            onChanged: state.isAnswered ? null : (picked) => setState(() => _picked = picked),
          ),
        ];
      case ExerciseKind.listen || ExerciseKind.typeWord:
        return [
          AnswerField(
            controller: _text,
            hint: l10n.answerHint,
            autofocus: true,
            enabled: !state.isAnswered,
            onSubmitted: _submitText,
          ),
          if (state.closeTries > 0 && !state.isAnswered)
            Padding(
              padding: EdgeInsets.only(top: 10.h),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.answerClose,
                  style: TextStyle(color: context.palette.warning, fontSize: 15.sp, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ];
    }
  }

  Widget _footer(AppLocalizations l10n) {
    final state = widget.state;
    final cubit = context.read<PracticeCubit>();
    if (_exercise.kind == ExerciseKind.introduce) {
      return SessionPrimaryButton(label: l10n.continueLabel, onPressed: cubit.next);
    }
    if (state.isAnswered) return _Feedback(state: state, onNext: cubit.next);

    final giveUp = _QuietButton(label: l10n.dontKnow, onPressed: cubit.giveUp);
    if (_exercise.kind == ExerciseKind.arrange) {
      final isFull = _picked.length == _exercise.options.length;
      return Column(
        children: [
          SessionPrimaryButton(
            label: l10n.checkAnswer,
            onPressed: isFull ? () => cubit.answer([for (final i in _picked) _exercise.options[i]].join(' ')) : null,
          ),
          giveUp,
        ],
      );
    }
    if (!_exercise.kind.isTyped) return giveUp;
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: _text,
          builder: (_, value, __) => SessionPrimaryButton(
            label: l10n.checkAnswer,
            onPressed: value.text.trim().isEmpty ? null : _submitText,
          ),
        ),
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            giveUp,
            if (_exercise.kind == ExerciseKind.listen)
              _QuietButton(label: l10n.cannotListen, onPressed: cubit.skipListening),
          ],
        ),
      ],
    );
  }
}

class _QuietButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _QuietButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: context.palette.ink.withValues(alpha: 0.75),
          minimumSize: const Size(0, 44),
        ),
        child: Text(label, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
      );
}

class _Feedback extends StatelessWidget {
  final PracticeState state;
  final VoidCallback onNext;

  const _Feedback({required this.state, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final exercise = state.current;
    final color = state.isCorrect ? palette.positive : palette.warning;
    return Entrance(
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(22.r),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  Icon(state.isCorrect ? Icons.check_circle_rounded : Icons.info_rounded, color: color, size: 22.sp),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      state.isCorrect ? l10n.answerCorrect : l10n.answerWrong,
                      style: TextStyle(color: color, fontSize: 17.sp, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            if (exercise.sentence != null)
              HighlightedSentence(exercise.sentence!)
            else
              Text(
                '${exercise.word.word}: ${exercise.word.meaning}',
                style: TextStyle(color: palette.ink, fontSize: 16.sp, height: 1.35),
              ),
            SizedBox(height: 14.h),
            SessionPrimaryButton(label: l10n.continueLabel, onPressed: onNext),
          ],
        ),
      ),
    );
  }
}
