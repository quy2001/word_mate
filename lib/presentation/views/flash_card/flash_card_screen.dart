import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/celebration.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/views/practice/practice_screen.dart';
import 'package:word_mate/presentation/widgets/session/session_widgets.dart';
import 'bloc/flash_card_bloc.dart';
import 'bloc/flash_card_event.dart';
import 'bloc/flash_card_state.dart';
import 'widgets/flash_card_face.dart';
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
  final _sceneCache = SceneCache();

  /// Chỉ chia bài ở lượt mở đầu, không lặp lại khi hoàn tác về thẻ đầu.
  bool _isDealt = false;

  @override
  void dispose() {
    _swipeController.dispose();
    _sceneCache.dispose();
    super.dispose();
  }

  CardScene _scene(FlashCardState state) {
    final history = state.swipeHistory;
    final known = history.where((k) => k).length;
    return CardScene(
      learned: known,
      // Vừa nhớ được một từ thì vật thể mới nở ra trên thẻ kế tiếp
      before: known - (history.isNotEmpty && history.last ? 1 : 0),
      goal: state.cards.length,
      cache: _sceneCache,
    );
  }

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

    final scene = _scene(state);
    final dealIn = !_isDealt;
    _isDealt = true;

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, 8.h, side, 14.h),
            child: SwipeableCardStack(
              // Đổi key để tạo lại trạng thái kéo khi sang thẻ khác
              key: ValueKey(state.currentIndex),
              controller: _swipeController,
              dealIn: dealIn,
              nextCard: hasNext ? FlashCardBack(scene: scene) : null,
              thirdCard: state.currentIndex + 2 < state.cards.length ? FlashCardBack(scene: scene) : null,
              onSwipeLeft: () => bloc.add(SwipeCardEvent(isKnown: false)),
              onSwipeRight: () => bloc.add(SwipeCardEvent(isKnown: true)),
              card: FlashCardWidget(
                cardData: card,
                isFlipped: state.isFlipped,
                pull: _swipeController.pull,
                scene: scene,
                onFlip: () => bloc.add(FlipCardEvent()),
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
                  pull: _swipeController.pull,
                  side: -1,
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
                  pull: _swipeController.pull,
                  side: 1,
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

class _AnswerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final VoidCallback onPressed;

  /// Kéo thẻ về phía [side] thì nút phồng và sáng dần lên.
  final ValueListenable<Offset> pull;
  final int side;

  const _AnswerButton({
    required this.pull,
    required this.side,
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: pull,
      builder: (_, offset, __) => _buildButton((offset.dx * side).clamp(0.0, 1.0)),
    );
  }

  Widget _buildButton(double lit) {
    return Transform.scale(
      scale: 1 + 0.06 * lit,
      child: Pressable(
        scale: 0.92,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: color,
            backgroundColor: color.withValues(alpha: 0.14 + 0.26 * lit),
            side: BorderSide(color: color.withValues(alpha: 0.7 + 0.3 * lit), width: 1.5 + lit),
            padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 8.w),
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22.r)),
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
      ),
    );
  }
}
