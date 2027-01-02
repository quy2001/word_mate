import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/views/add_word/add_word_bottom_sheet.dart';
import 'package:word_mate/presentation/views/topics/bloc/topic_words_bloc.dart';
import 'package:word_mate/presentation/views/topics/bloc/topic_words_event.dart';
import 'package:word_mate/presentation/views/topics/bloc/topic_words_state.dart';
import 'package:word_mate/presentation/views/flash_card/flash_card_screen.dart';
import 'package:word_mate/presentation/views/practice/practice_screen.dart';
import 'package:word_mate/presentation/views/use_word/use_word_screen.dart';
import 'package:word_mate/presentation/views/word_detail/word_detail_screen.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/presentation/views/word_packs/word_packs_screen.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';
import 'package:word_mate/presentation/widgets/session/study_mode_tile.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/load_error_view.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';

class TopicWordsScreen extends StatelessWidget {
  final int? initialTopicId;
  final String? initialTopicName;

  const TopicWordsScreen({
    super.key,
    this.initialTopicId,
    this.initialTopicName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TopicWordsBloc>(
      create: (context) => injector<TopicWordsBloc>()
        ..add(InitTopicWordsEvent(initialTopicId: initialTopicId)),
      child: _TopicWordsScreenContent(
        initialTopicId: initialTopicId,
        initialTopicName: initialTopicName,
      ),
    );
  }
}

class _TopicWordsScreenContent extends StatefulWidget {
  final int? initialTopicId;
  final String? initialTopicName;
  const _TopicWordsScreenContent({
    this.initialTopicId,
    this.initialTopicName,
  });

  @override
  State<_TopicWordsScreenContent> createState() =>
      _TopicWordsScreenContentState();
}

class _TopicWordsScreenContentState extends State<_TopicWordsScreenContent> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Bộ từ có sẵn của chủ đề đang mở. Xét theo tên đã lưu, không theo tên đang hiện.
  WordPackId? _packOf(TopicWordsState state) {
    for (final topic in state.topics) {
      if (topic['topic_id'] == state.selectedTopicId) return WordPackId.ofTopic(topic['name'] as String?);
    }
    return null;
  }

  Future<void> _study(BuildContext context, int? topicId) async {
    final mode = await showStudyModes(context);
    if (mode == null || !context.mounted) return;
    await Navigator.of(context).push(switch (mode) {
      StudyMode.exercises => PracticeScreen.route(topicId: topicId),
      StudyMode.sentences => UseWordScreen.route(topicId: topicId),
      StudyMode.flashCards => MaterialPageRoute<void>(
          settings: const RouteSettings(name: FlashCardScreen.routeName),
          builder: (_) => FlashCardScreen(topicId: topicId),
        ),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Custom Top App Bar
              Padding(
                padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.grid), vertical: 10.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      tooltip: l10n.goBack,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    SizedBox(
                      width: 8.w,
                    ),
                    Expanded(
                      child: Text(
                        AppUtils.getLocalizedTopicName(
                          topicId: widget.initialTopicId,
                          rawName: widget.initialTopicName,
                          l10n: l10n,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: context.palette.ink,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    BlocBuilder<TopicWordsBloc, TopicWordsState>(
                      builder: (context, state) => FilledButton.icon(
                        onPressed: state.cards.isEmpty
                            ? null
                            : () => _study(context, state.selectedTopicId),
                        style: FilledButton.styleFrom(
                          backgroundColor: context.palette.accentStrong,
                          foregroundColor: context.palette.onAccent,
                          disabledBackgroundColor: context.palette.fill(0.08),
                          disabledForegroundColor: context.palette.ink.withValues(alpha: 0.4),
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          minimumSize: const Size(0, 44),
                        ),
                        icon: Icon(Icons.style_rounded, size: 18.sp),
                        label: Text(l10n.study, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),

              // Bloc State Builder
              Expanded(
                child: BlocBuilder<TopicWordsBloc, TopicWordsState>(
                  builder: (context, state) {
                    if (state.status == TopicWordsStatus.initial ||
                        (state.status == TopicWordsStatus.loading &&
                            state.topics.isEmpty)) {
                      return Center(
                        child:
                            CircularProgressIndicator(color: context.palette.accent),
                      );
                    }

                    if (state.status == TopicWordsStatus.error) {
                      return LoadErrorView(
                        message: l10n.failedToLoadVocab,
                        onRetry: () => context
                            .read<TopicWordsBloc>()
                            .add(InitTopicWordsEvent(initialTopicId: state.selectedTopicId)),
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Search bar & Words count info
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.grid)),
                          child: Container(
                            decoration: BoxDecoration(
                              color: context.palette.fill(0.06),
                              borderRadius: BorderRadius.circular(30.r),
                              border: Border.all(
                                color: context.palette.line(0.12),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                SizedBox(width: 16.w),
                                Icon(
                                  Icons.assignment_outlined,
                                  color: context.palette.ink.withValues(alpha: 0.4),
                                  size: 20.sp,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  l10n.wordsCount(state.cards.length),
                                  style: TextStyle(
                                    color: context.palette.ink.withValues(alpha: 0.6),
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: TextField(
                                    controller: _searchController,
                                    textInputAction: TextInputAction.search,
                                    onChanged: (val) {
                                      context
                                          .read<TopicWordsBloc>()
                                          .add(SearchWordsEvent(val));
                                    },
                                    style: TextStyle(
                                        color: context.palette.ink, fontSize: 16.sp),
                                    decoration: InputDecoration(
                                      hintText: l10n.searchWord,
                                      hintStyle: TextStyle(
                                        color:
                                            context.palette.ink.withValues(alpha: 0.65),
                                        fontSize: 15.sp,
                                      ),
                                      border: InputBorder.none,
                                    ),
                                  ),
                                ),
                                Container(
                                  margin: EdgeInsets.all(4.w),
                                  padding: EdgeInsets.all(10.w),
                                  decoration: BoxDecoration(
                                    color: context.palette.searchButton,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.search,
                                    color: context.palette.onAccent,
                                    size: 16.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 16.h),

                        // Vocabulary Words cards list
                        Expanded(
                          child: state.cards.isEmpty
                              ? _EmptyTopic(
                                  isSearching: state.searchQuery.trim().isNotEmpty,
                                  pack: _packOf(state),
                                )
                              : _WordList(cards: state.cards),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      // Đang gõ tìm kiếm thì cất nút thêm, khỏi che kết quả trên bàn phím
      floatingActionButton: MediaQuery.viewInsetsOf(context).bottom > 0 ? null : BlocBuilder<TopicWordsBloc, TopicWordsState>(
        builder: (context, state) {
          final currentTopicId = state.selectedTopicId;
          return FloatingActionButton(
            tooltip: l10n.newWord,
            onPressed: () async {
              final result = await showAddWordBottomSheet(
                context,
                preSelectedTopicId: currentTopicId,
                hideTopicSelector: currentTopicId != null,
              );

              if (result == true && context.mounted) {
                context.read<TopicWordsBloc>().add(RefreshWordsEvent());
              }
            },
            backgroundColor: context.palette.accent,
            shape: const CircleBorder(),
            child: Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [context.palette.accent, context.palette.accentDeep],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.palette.accent.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.add,
                color: context.palette.onAccent,
                size: 28.sp,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Chủ đề chưa có từ: mời thêm bộ từ có sẵn nếu chủ đề này có.
class _EmptyTopic extends StatelessWidget {
  final bool isSearching;
  final WordPackId? pack;

  const _EmptyTopic({required this.isSearching, required this.pack});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          context.sidePadding(32.w, ContentWidth.form), 0, context.sidePadding(32.w, ContentWidth.form), 90.h),
        child: Column(
          children: [
            Text(
              isSearching ? l10n.noWordsFound : '${l10n.emptyTopicTitle}\n${l10n.emptyTopicMessage}',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 16.sp, height: 1.4),
            ),
            if (pack != null && !isSearching) ...[
              SizedBox(height: 20.h),
              HomePrimaryButton(
                label: l10n.viewPack,
                icon: Icons.auto_stories_rounded,
                onPressed: () async {
                  final bloc = context.read<TopicWordsBloc>();
                  final added = await Navigator.of(context).push(WordPacksScreen.route(only: pack));
                  if (added == true && !bloc.isClosed) bloc.add(RefreshWordsEvent());
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Danh sách từ, màn rộng thì chia hai hoặc ba cột.
class _WordList extends StatelessWidget {
  final List<Map<String, dynamic>> cards;

  const _WordList({required this.cards});

  @override
  Widget build(BuildContext context) {
    final columns = context.columns(ContentWidth.grid, minWidth: 300);
    final side = context.sidePadding(20.w, ContentWidth.grid);

    Widget card(int index) {
      final card = cards[index];
      return Entrance(
        index: index,
        child: Pressable(
          child: _WordCard(
            card: card,
            onPlayAudio: () => AudioHelper().playWord(
              context,
              word: card['word'] as String? ?? '',
            ),
          ),
        ),
      );
    }

    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(side, 4.h, side, 80.h + MediaQuery.paddingOf(context).bottom),
      itemCount: (cards.length / columns).ceil(),
      separatorBuilder: (_, __) => SizedBox(height: 16.h),
      itemBuilder: (_, row) {
        if (columns == 1) return card(row);
        final first = row * columns;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = first; i < first + columns; i++) ...[
                if (i > first) SizedBox(width: 16.w),
                Expanded(child: i < cards.length ? card(i) : const SizedBox.shrink()),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _WordCard extends StatelessWidget {
  final Map<String, dynamic> card;
  final VoidCallback? onPlayAudio;

  const _WordCard({
    required this.card,
    this.onPlayAudio,
  });

  String _formatTimeAgo(BuildContext context, int timestampSeconds) {
    if (timestampSeconds == 0) return '';
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final createdAt =
        DateTime.fromMillisecondsSinceEpoch(timestampSeconds * 1000);
    final difference = now.difference(createdAt);

    int seconds = difference.inSeconds;
    if (seconds < 0) seconds = 0;

    if (seconds < 60) {
      return l10n.timeSeconds(seconds);
    }

    int minutes = difference.inMinutes;
    if (minutes < 60) {
      return l10n.timeMinutes(minutes);
    }

    int hours = difference.inHours;
    if (hours < 24) {
      return l10n.timeHours(hours);
    }

    int days = difference.inDays;
    if (days < 30) {
      return l10n.timeDays(days);
    } else if (days < 365) {
      final months = (days / 30).floor();
      return l10n.timeMonths(months);
    } else {
      final years = (days / 365).floor();
      return l10n.timeYears(years);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final word = card['word'] as String? ?? '';
    final meaning = card['meaning'] as String? ?? '';
    final type = card['type'] as String? ?? '';
    final ipa = card['ipa'] as String? ?? '';
    final createdAtTs = card['created_at'] as int? ?? 0;

    return GestureDetector(
      onTap: () async {
        final cardId = card['card_id'] as int?;
        if (cardId != null) {
          final bloc = context.read<TopicWordsBloc>();
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => WordDetailScreen(cardId: cardId),
            ),
          );
          // Từ có thể đã được sửa hoặc xoá ở màn chi tiết
          if (!bloc.isClosed) bloc.add(RefreshWordsEvent());
        }
      },
      child: Container(
            padding: EdgeInsets.all(20.w),
            decoration: BoxDecoration(
              color: context.palette.tile,
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(
                color: context.palette.line(0.08),
                width: 1.5,
              ),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type and IPA row
                  Row(
                    children: [
                      if (type.isNotEmpty) ...[
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 10.w, vertical: 4.h),
                          decoration: BoxDecoration(
                            color:
                                context.palette.accentAlt.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            AppUtils.getLocalizedWordType(type, l10n).toUpperCase(),
                            style: TextStyle(
                              color: context.palette.accentLink,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        SizedBox(width: 8.w),
                      ],
                      Expanded(
                        child: Text(
                          ipa,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: context.palette.positive,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        _formatTimeAgo(context, createdAtTs),
                        style: TextStyle(
                          color: context.palette.ink.withValues(alpha: 0.6),
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              word,
                              style: TextStyle(
                                color: context.palette.ink,
                                fontSize: 22.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 6.h),
                            Text(
                              meaning,
                              style: TextStyle(
                                color: context.palette.ink.withValues(alpha: 0.7),
                                fontSize: 16.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(width: 8.w),
                      CircleIconButton(
                        icon: Icons.volume_up_rounded,
                        tooltip: l10n.listen,
                        onPressed: onPlayAudio,
                      ),
                    ],
                  ),
                ],
              ),
        ),
    );
  }
}
