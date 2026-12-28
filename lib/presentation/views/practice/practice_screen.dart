import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/practice/practice_cubit.dart';
import 'package:word_mate/presentation/views/practice/widgets/exercise_view.dart';
import 'package:word_mate/presentation/views/use_word/use_word_screen.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/widgets/session/session_widgets.dart';

/// Phiên bài tập ôn từ: trắc nghiệm, nghe viết, điền từ, xếp câu.
class PracticeScreen extends StatelessWidget {
  static const routeName = 'practice';

  /// Không chọn chủ đề hay từ cụ thể thì lấy các từ đã học.
  final int? topicId;
  final List<int>? cardIds;

  const PracticeScreen({super.key, this.topicId, this.cardIds});

  static Route<void> route({int? topicId, List<int>? cardIds}) => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => PracticeScreen(topicId: topicId, cardIds: cardIds),
      );

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => injector<PracticeCubit>()..load(topicId: topicId, cardIds: cardIds),
        child: Scaffold(
          body: GradientBackground(
            child: SafeArea(
              child: BlocConsumer<PracticeCubit, PracticeState>(
                listenWhen: (before, now) =>
                    before.status == PracticeStatus.active && now.status == PracticeStatus.finished,
                listener: (context, state) {
                  if (state.missed.length * 2 <= state.words.length) Celebration.show(context);
                },
                builder: (context, state) => Column(
                  children: [
                    SessionHeader(
                      done: state.status == PracticeStatus.finished ? state.exercises.length : state.index,
                      total: state.exercises.length,
                    ),
                    Expanded(child: _body(context, state)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

  Widget _body(BuildContext context, PracticeState state) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final cubit = context.read<PracticeCubit>();
    void goBack() => Navigator.of(context).pop();
    switch (state.status) {
      case PracticeStatus.loading:
        return Center(child: CircularProgressIndicator(color: palette.accent));
      case PracticeStatus.error:
        return SessionResult(
          icon: Icons.error_outline_rounded,
          iconColor: palette.warning,
          title: l10n.failedToLoadCards,
          actions: [
            SessionPrimaryButton(
              label: l10n.retry,
              onPressed: () => cubit.load(topicId: topicId, cardIds: cardIds),
            ),
          ],
        );
      case PracticeStatus.empty:
        return SessionResult(
          icon: Icons.edit_note_rounded,
          iconColor: palette.accentSoft,
          title: l10n.practiceEmpty,
          message: l10n.practiceEmptyMessage,
          actions: [SessionPrimaryButton(label: l10n.goBack, onPressed: goBack)],
        );
      case PracticeStatus.active:
        return ExerciseView(key: ValueKey((state.index, state.current.kind)), state: state);
      case PracticeStatus.finished:
        final missed = state.missed.toList();
        return SessionResult(
          icon: Icons.check_circle_outline_rounded,
          iconColor: palette.positive,
          isDone: true,
          title: l10n.practiceDone,
          message: l10n.practiceResult(state.words.length - missed.length, state.words.length),
          details: _WordResults(state: state),
          actions: [
            if (missed.isNotEmpty)
              SessionPrimaryButton(
                label: l10n.practiceRetry(missed.length),
                onPressed: () => cubit.load(cardIds: missed),
              ),
            // Làm được bài rồi thì bước tiếp theo là tự dùng từ
            if (missed.isEmpty)
              SessionPrimaryButton(label: l10n.useTheseWords, onPressed: () => _useWords(context, state))
            else
              SessionSecondaryButton(label: l10n.useTheseWords, onPressed: () => _useWords(context, state)),
            SessionSecondaryButton(label: l10n.goBack, onPressed: goBack),
          ],
        );
    }
  }

  void _useWords(BuildContext context, PracticeState state) =>
      Navigator.of(context).pushReplacement(UseWordScreen.route(cardIds: [for (final w in state.words) w.id]));
}

class _WordResults extends StatelessWidget {
  final PracticeState state;

  const _WordResults({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    return Column(
      children: [
        for (final word in state.words)
          Builder(builder: (context) {
            final isRight = !state.missed.contains(word.id);
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 5.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    isRight ? Icons.check_circle_rounded : Icons.replay_circle_filled_rounded,
                    semanticLabel: isRight ? l10n.remembered : l10n.notRemembered,
                    color: isRight ? palette.positive : palette.warning,
                    size: 20.sp,
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: word.word, style: const TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(
                          text: '  ${word.meaning}',
                          style: TextStyle(color: palette.ink.withValues(alpha: 0.7)),
                        ),
                      ]),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: palette.ink, fontSize: 15.sp),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
