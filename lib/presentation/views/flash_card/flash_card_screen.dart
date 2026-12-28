import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/views/practice/practice_screen.dart';
import 'package:word_mate/presentation/widgets/session/session_widgets.dart';
import 'bloc/flash_card_bloc.dart';
import 'bloc/flash_card_event.dart';
import 'bloc/flash_card_state.dart';
import 'widgets/flash_card_widget.dart';
import 'widgets/swipeable_card_stack.dart';

class FlashCardScreen extends StatelessWidget {
  static const routeName = 'flash-card';

  final int? topicId;
  final bool isReviewMode;
  final int extraNew;

  const FlashCardScreen({super.key, this.topicId, this.isReviewMode = false, this.extraNew = 0});

  @override
  Widget build(BuildContext context) {
    final loadEvent = LoadFlashCards(
      topicId: topicId,
      isReviewMode: isReviewMode,
      extraNew: extraNew,
    );
    return BlocProvider(
      create: (_) => injector<FlashCardBloc>()..add(loadEvent),
      child: _FlashCardView(loadEvent: loadEvent),
    );
  }
}

class _FlashCardView extends StatefulWidget {
  final LoadFlashCards loadEvent;

  const _FlashCardView({required this.loadEvent});

  @override
  State<_FlashCardView> createState() => _FlashCardViewState();
}

class _FlashCardViewState extends State<_FlashCardView> {
  final _swipeController = SwipeCardController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: BlocConsumer<FlashCardBloc, FlashCardState>(
            listenWhen: (before, now) =>
                before.status == FlashCardStatus.loaded && now.status == FlashCardStatus.finished,
            listener: (context, state) {
              // Nhớ được từ một nửa trở lên mới tung hoa
              final known = state.swipeHistory.where((k) => k).length;
              if (state.cards.isNotEmpty && known * 2 >= state.cards.length) Celebration.show(context);
            },
            builder: (context, state) {
              return Column(
                children: [
                  SessionHeader(done: state.currentIndex, total: state.cards.length),
                  Expanded(child: _buildBody(context, state)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, FlashCardState state) {
    final l10n = AppLocalizations.of(context)!;
    switch (state.status) {
      case FlashCardStatus.initial:
      case FlashCardStatus.loading:
        return Center(child: CircularProgressIndicator(color: context.palette.accent));
      case FlashCardStatus.error:
        return SessionResult(
          icon: Icons.error_outline_rounded,
          iconColor: context.palette.warning,
          title: l10n.failedToLoadCards,
          actions: [
            SessionPrimaryButton(
              label: l10n.retry,
              onPressed: () => context.read<FlashCardBloc>().add(widget.loadEvent),
            ),
          ],
        );
      case FlashCardStatus.finished:
        return state.cards.isEmpty ? _buildEmpty(context) : _buildFinished(context, state);
      case FlashCardStatus.loaded:
        return _buildStudy(context, state);
    }
  }

  Widget _buildStudy(BuildContext context, FlashCardState state) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<FlashCardBloc>();
    final card = state.cards[state.currentIndex];
    final hasNext = state.currentIndex + 1 < state.cards.length;
    final side = context.sidePadding(16.w, ContentWidth.card);

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 8.h, side, 16.h),
            child: SwipeableCardStack(
              // Đổi key để tạo lại trạng thái kéo khi sang thẻ khác
              key: ValueKey(state.currentIndex),
              controller: _swipeController,
              nextCard: hasNext
                  ? FlashCardWidget(cardData: state.cards[state.currentIndex + 1])
                  : null,
              onSwipeLeft: () => bloc.add(SwipeCardEvent(isKnown: false)),
              onSwipeRight: () => bloc.add(SwipeCardEvent(isKnown: true)),
              leftOverlay: _SwipeOverlay(
                label: l10n.notRemembered,
                color: context.palette.warning,
                angle: -0.16,
              ),
              rightOverlay: _SwipeOverlay(
                label: l10n.remembered,
                color: context.palette.positive,
                angle: 0.16,
              ),
              card: FlashCardWidget(
                cardData: card,
                isFlipped: state.isFlipped,
                onFlip: () => bloc.add(FlipCardEvent()),
                onPlayAudio: () => AudioHelper().playWord(
                  context,
                  word: card['word'] as String? ?? '',
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(side, 0, side, 16.h),
          child: Row(
            children: [
              Expanded(
                child: _AnswerButton(
                  icon: Icons.close_rounded,
                  label: l10n.notRemembered,
                  count: state.swipeHistory.where((known) => !known).length,
                  color: context.palette.warning,
                  onPressed: () => _swipeController.swipe(isRight: false),
                ),
              ),
              SizedBox(width: 10.w),
              CircleIconButton(
                icon: Icons.undo_rounded,
                tooltip: l10n.undo,
                onPressed: state.currentIndex > 0 ? () => bloc.add(UndoSwipeEvent()) : null,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _AnswerButton(
                  icon: Icons.check_rounded,
                  label: l10n.remembered,
                  count: state.swipeHistory.where((known) => known).length,
                  color: context.palette.positive,
                  onPressed: () => _swipeController.swipe(isRight: true),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isReview = widget.loadEvent.isReviewMode;
    return SessionResult(
      icon: isReview ? Icons.check_circle_outline_rounded : Icons.style_outlined,
      iconColor: isReview ? context.palette.positive : context.palette.accentSoft,
      title: isReview ? l10n.noWordsDue : l10n.emptyTopicTitle,
      message: isReview ? null : l10n.emptyTopicMessage,
      actions: [
        SessionPrimaryButton(label: l10n.goBack, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }

  Widget _buildFinished(BuildContext context, FlashCardState state) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<FlashCardBloc>();
    final total = state.cards.length;
    final known = state.swipeHistory.where((k) => k).length;
    final unknown = total - known;
    final remaining = state.remainingDue;

    return SessionResult(
      icon: Icons.check_circle_outline_rounded,
      iconColor: context.palette.positive,
      isDone: true,
      title: l10n.completed,
      message: l10n.sessionResult(known, total),
      actions: [
        if (remaining > 0)
          SessionPrimaryButton(
            label: l10n.continueReview(remaining),
            // Ôn tiếp phần còn lại của hôm nay, không cộng thêm từ mới lần nữa
            onPressed: () => bloc.add(LoadFlashCards(isReviewMode: true)),
          ),
        if (unknown > 0 && remaining > 0)
          SessionSecondaryButton(
            label: l10n.restudyUnknown(unknown),
            onPressed: () => bloc.add(RestudyUnknownEvent()),
          )
        else if (unknown > 0)
          SessionPrimaryButton(
            label: l10n.restudyUnknown(unknown),
            onPressed: () => bloc.add(RestudyUnknownEvent()),
          ),
        // Vừa xem thẻ xong thì làm bài tập ngay với chính các từ này
        if (remaining == 0)
          SessionSecondaryButton(
            label: l10n.practiceTheseWords,
            onPressed: () => Navigator.of(context).pushReplacement(
              PracticeScreen.route(cardIds: {for (final c in state.cards) c['card_id'] as int}.toList()),
            ),
          ),
        if (unknown > 0 || remaining > 0)
          SessionSecondaryButton(label: l10n.goBack, onPressed: () => Navigator.of(context).pop())
        else
          SessionPrimaryButton(label: l10n.goBack, onPressed: () => Navigator.of(context).pop()),
        TextButton.icon(
          onPressed: () => bloc.add(UndoSwipeEvent()),
          style: TextButton.styleFrom(foregroundColor: context.palette.ink.withValues(alpha: 0.7)),
          icon: Icon(Icons.undo_rounded, size: 18.sp),
          label: Text(l10n.undo, style: TextStyle(fontSize: 14.sp)),
        ),
      ],
    );
  }
}

class _SwipeOverlay extends StatelessWidget {
  final String label;
  final Color color;
  final double angle;

  const _SwipeOverlay({required this.label, required this.color, required this.angle});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Dấu nằm ở góc còn thấy được khi thẻ trượt đi
      alignment: angle > 0 ? Alignment.topLeft : Alignment.topRight,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: color, width: 2),
      ),
      child: Transform.rotate(
        angle: -angle,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: context.palette.flashCard,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: color, width: 3),
          ),
          child: Text(
            label,
            style: TextStyle(color: color, fontSize: 24.sp, fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final VoidCallback onPressed;

  const _AnswerButton({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.95,
      child: OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        backgroundColor: color.withValues(alpha: 0.12),
        side: BorderSide(color: color.withValues(alpha: 0.7), width: 1.5),
        padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20.sp),
            SizedBox(width: 6.w),
            Text(
              count > 0 ? '$label · $count' : label,
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
