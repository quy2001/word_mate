import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/domain/services/sentence_check.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/use_word/use_word_cubit.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/widgets/session/answer_field.dart';
import 'package:word_mate/presentation/widgets/session/highlighted_sentence.dart';
import 'package:word_mate/presentation/widgets/session/session_body.dart';
import 'package:word_mate/presentation/widgets/session/session_widgets.dart';
import 'package:word_mate/presentation/widgets/session/word_prompt_card.dart';

/// Dùng từ vào câu của mình: xem câu mẫu, viết câu, lưu lại.
class UseWordScreen extends StatelessWidget {
  static const routeName = 'use-word';

  final int? topicId;
  final List<int>? cardIds;

  const UseWordScreen({super.key, this.topicId, this.cardIds});

  static Route<void> route({int? topicId, List<int>? cardIds}) => MaterialPageRoute(
        settings: const RouteSettings(name: routeName),
        builder: (_) => UseWordScreen(topicId: topicId, cardIds: cardIds),
      );

  @override
  Widget build(BuildContext context) {
    // Đọc ở ngoài Scaffold vì Scaffold giấu bàn phím với phần bên trong
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    return BlocProvider(
        create: (_) => injector<UseWordCubit>()..load(topicId: topicId, cardIds: cardIds),
        child: Scaffold(
          body: GradientBackground(
            child: SafeArea(
              child: BlocBuilder<UseWordCubit, UseWordState>(
                builder: (context, state) => Column(
                  children: [
                    SessionHeader(
                      done: state.status == UseWordStatus.finished ? state.words.length : state.index,
                      total: state.words.length,
                    ),
                    Expanded(child: _body(context, state, isTyping: isTyping)),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  }

  Widget _body(BuildContext context, UseWordState state, {required bool isTyping}) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    void goBack() => Navigator.of(context).pop();
    switch (state.status) {
      case UseWordStatus.loading:
        return Center(child: CircularProgressIndicator(color: palette.accent));
      case UseWordStatus.error:
        return SessionResult(
          icon: Icons.error_outline_rounded,
          iconColor: palette.warning,
          title: l10n.failedToLoadCards,
          actions: [
            SessionPrimaryButton(
              label: l10n.retry,
              onPressed: () => context.read<UseWordCubit>().load(topicId: topicId, cardIds: cardIds),
            ),
          ],
        );
      case UseWordStatus.empty:
        return SessionResult(
          icon: Icons.edit_note_rounded,
          iconColor: palette.accentSoft,
          title: l10n.practiceEmpty,
          message: l10n.practiceEmptyMessage,
          actions: [SessionPrimaryButton(label: l10n.goBack, onPressed: goBack)],
        );
      case UseWordStatus.finished:
        final count = state.savedCount;
        return SessionResult(
          icon: Icons.edit_note_rounded,
          iconColor: count > 0 ? palette.positive : palette.accentSoft,
          isDone: count > 0,
          title: count > 0 ? l10n.sentencesDone(count) : l10n.sentencesNone,
          message: count > 0 ? l10n.sentencesDoneMessage : null,
          actions: [SessionPrimaryButton(label: l10n.goBack, onPressed: goBack)],
        );
      case UseWordStatus.writing || UseWordStatus.saved:
        return _Writer(key: ValueKey(state.index), state: state, isTyping: isTyping);
    }
  }
}

class _Writer extends StatefulWidget {
  final UseWordState state;
  final bool isTyping;

  const _Writer({super.key, required this.state, required this.isTyping});

  @override
  State<_Writer> createState() => _WriterState();
}

class _WriterState extends State<_Writer> {
  final _text = TextEditingController();
  late int _idea = widget.state.word.id + DateTime.now().day;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    context.read<UseWordCubit>().save(_text.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final state = widget.state;
    final cubit = context.read<UseWordCubit>();
    final isSaved = state.status == UseWordStatus.saved;
    final label = TextStyle(color: palette.ink, fontSize: 16.sp, fontWeight: FontWeight.w700);
    final note = TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 14.sp, height: 1.4);
    final nextLabel = state.isLast ? l10n.finish : l10n.nextWord;

    // Đặt sát ô viết để bàn phím không che mất
    final spelling = [
      if (state.unknownWords.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: 8.h),
          child: Semantics(
            liveRegion: true,
            child: Text(
              l10n.checkSpelling(state.unknownWords.join(', ')),
              style: note.copyWith(color: palette.warning, fontWeight: FontWeight.w600),
            ),
          ),
        ),
    ];
    final samples = [
      if (state.examples.isNotEmpty) ...[
        SizedBox(height: 18.h),
        Text(l10n.sampleSentences, style: label),
        for (final sentence in state.examples)
          Padding(padding: EdgeInsets.only(top: 8.h), child: HighlightedSentence(sentence)),
      ],
    ];
    if (isSaved) {
      return SessionBody(
        footer: SessionPrimaryButton(label: nextLabel, onPressed: cubit.next),
        children: [
          Semantics(liveRegion: true, child: Text(l10n.sentenceSaved, style: label.copyWith(fontSize: 18.sp))),
          SizedBox(height: 12.h),
          Entrance(
            child: PromptCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      state.savedText,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  CircleIconButton(
                    icon: Icons.volume_up_rounded,
                    tooltip: l10n.listenSentence,
                    onPressed: () => AudioHelper().playWord(context, word: state.savedText),
                  ),
                ],
              ),
            ),
          ),
          ...spelling,
          SizedBox(height: 12.h),
          Text(l10n.grammarNote, style: note),
          ...samples,
        ],
      );
    }

    final ideas = [l10n.idea1, l10n.idea2, l10n.idea3, l10n.idea4, l10n.idea5, l10n.idea6];
    return SessionBody(
      footer: Column(
        children: [
          if (state.saveFailed)
            Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: Text(l10n.failedToSaveWord, style: note.copyWith(color: palette.dangerText)),
            ),
          SessionPrimaryButton(
            label: l10n.saveSentence,
            onPressed: state.check.canSave && !state.isSaving ? _save : null,
          ),
          // Đang gõ thì nhường chỗ cho câu và các dòng nhắc
          if (!widget.isTyping)
            TextButton(
              onPressed: state.isSaving ? null : cubit.next,
              style: TextButton.styleFrom(
                foregroundColor: palette.ink.withValues(alpha: 0.75),
                minimumSize: const Size(0, 44),
              ),
              child: Text(l10n.skip, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      children: [
        Text(l10n.writeWithWord, style: label.copyWith(fontSize: 18.sp)),
        SizedBox(height: 12.h),
        Entrance(child: WordPromptCard(word: state.word, showMeaning: true)),
        SizedBox(height: 14.h),
        Row(
          children: [
            Icon(Icons.lightbulb_outline_rounded, color: palette.accentInk, size: 20.sp),
            SizedBox(width: 8.w),
            Expanded(child: Text(ideas[_idea % ideas.length], style: note.copyWith(color: palette.ink))),
            IconButton(
              tooltip: l10n.changeIdea,
              onPressed: () => setState(() => _idea++),
              icon: Icon(Icons.refresh_rounded, color: palette.ink.withValues(alpha: 0.7), size: 20.sp),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        AnswerField(controller: _text, hint: l10n.sentenceHint, isSentence: true, onChanged: cubit.edit),
        ...spelling,
        SizedBox(height: 10.h),
        _CheckRow(l10n.checkUsesWord(state.word.word), isDone: state.check.usesWord),
        _CheckRow(l10n.checkLength(SentenceCheck.minWords), isDone: state.check.isLongEnough),
        _CheckRow(l10n.checkTidy, isDone: state.check.isTidy),
        ...samples,
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  final String text;
  final bool isDone;

  const _CheckRow(this.text, {required this.isDone});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      checked: isDone,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 3.h),
        child: Row(
          children: [
            Icon(
              isDone ? Icons.check_circle_rounded : Icons.circle_outlined,
              color: isDone ? palette.positive : palette.ink.withValues(alpha: 0.5),
              size: 18.sp,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: palette.ink.withValues(alpha: isDone ? 1 : 0.75), fontSize: 14.sp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
