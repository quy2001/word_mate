import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/domain/services/srs_scheduler.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_bloc.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_event.dart';
import 'package:word_mate/presentation/views/word_detail/bloc/word_detail_state.dart';
import 'package:word_mate/presentation/views/word_detail/word_usage_section.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/widgets/button_widget.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:animate_do/animate_do.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/presentation/views/edit_word/edit_word_bottom_sheet.dart';

class WordDetailScreen extends StatelessWidget {
  final int cardId;

  const WordDetailScreen({super.key, required this.cardId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => injector<WordDetailBloc>()..add(LoadWordDetailEvent(cardId)),
      child: const _WordDetailView(),
    );
  }
}

class _WordDetailView extends StatefulWidget {
  const _WordDetailView();

  @override
  State<_WordDetailView> createState() => _WordDetailViewState();
}

class _WordDetailViewState extends State<_WordDetailView> {
  Future<void> _handleEdit(BuildContext context, Map<String, dynamic> card) async {
    final result = await showEditWordBottomSheet(context, cardData: card);
    if (result == true && context.mounted) {
      context.read<WordDetailBloc>().add(LoadWordDetailEvent(card['card_id'] as int));
    }
  }

  void _confirmDelete(BuildContext context, int cardId) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (ctx) => AlertDialog(
        backgroundColor: context.palette.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
          side: BorderSide(
            color: context.palette.line(0.18),
            width: 1.2,
          ),
        ),
        title: Text(l10n.confirmDelete, style: TextStyle(color: context.palette.ink, fontWeight: FontWeight.bold)),
        content: Text(l10n.deleteWordConfirm, style: TextStyle(color: context.palette.ink.withValues(alpha: 0.8))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel, style: TextStyle(color: context.palette.ink.withValues(alpha: 0x99 / 255))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<WordDetailBloc>().add(DeleteWordEvent(cardId));
            },
            child: Text(l10n.delete, style: TextStyle(color: context.palette.deleteAction, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: GradientBackground(
        child: BlocConsumer<WordDetailBloc, WordDetailState>(
          listener: (context, state) {
            if (state.status == WordDetailStatus.deleted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.wordDeleted),
                  backgroundColor: Colors.green,
                ),
              );
              context.pop();
            } else if (state.status == WordDetailStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.cardData == null
                      ? l10n.failedToLoadVocab
                      : l10n.failedToDeleteWord),
                  backgroundColor: Colors.redAccent,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.status == WordDetailStatus.loading || state.status == WordDetailStatus.initial) {
              return Center(child: CircularProgressIndicator(color: context.palette.ink));
            }
            if (state.status == WordDetailStatus.failure && state.cardData == null) {
              return SafeArea(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.failedToLoadVocab,
                        style: TextStyle(color: context.palette.ink, fontSize: 16.sp),
                      ),
                      TextButton(onPressed: () => context.pop(), child: Text(l10n.goBack)),
                    ],
                  ),
                ),
              );
            }

            final card = state.cardData!;
            final word = card['word'] as String? ?? '';
            final meaning = card['meaning'] as String? ?? '';
            final type = card['type'] as String? ?? '';
            final ipa = card['ipa'] as String?;
            final example = card['example'] as String?;
            final streak = card['streak'] as int? ?? 0;
            final nextReviewTs = card['next_review_ts'] as int? ?? 0;
            final intervalDays = card['interval_days'] as int? ?? 0;

            // Calculate memory level
            final memoryLevel = SrsScheduler.memoryLevel(
              streak: streak,
              intervalDays: intervalDays,
            );
            
            final daysLeft = SrsScheduler.daysUntil(DateTime.now(), nextReviewTs);
            final nextReviewText = switch (daysLeft) {
              0 => l10n.nextToday,
              1 => l10n.nextTomorrow,
              _ => l10n.nextInDays(daysLeft),
            };

            return SafeArea(
              child: Column(
                children: [
                  // App Bar
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: context.sidePadding(16.w, ContentWidth.page), vertical: 8.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, color: context.palette.ink),
                          tooltip: l10n.goBack,
                          onPressed: () => context.pop(),
                        ),
                        Text(
                          l10n.wordDetail,
                          style: TextStyle(
                            color: context.palette.ink,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.palette.fill(0.1),
                          ),
                          child: IconButton(
                            icon: Icon(Icons.edit, color: context.palette.ink.withValues(alpha: 0xB3 / 255), size: 20),
                            tooltip: l10n.edit,
                            onPressed: () => _handleEdit(context, card),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.page), vertical: 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Main Card
                          FadeInUp(
                            duration: const Duration(milliseconds: 400),
                            child: _buildGlassContainer(
                              child: Padding(
                                padding: EdgeInsets.all(24.w),
                                child: Column(
                                  children: [
                                    Align(
                                      alignment: Alignment.topLeft,
                                      child: _buildBadge(AppUtils.getLocalizedWordType(type, l10n).toUpperCase()),
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      word,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: context.palette.ink,
                                        fontSize: 28.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 12.h),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        if (ipa != null && ipa.isNotEmpty) ...[
                                          Flexible(
                                            child: Text(
                                              ipa,
                                              style: TextStyle(
                                                color: context.palette.success,
                                                fontSize: 18.sp,
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 8.w),
                                        ],
                                        CircleIconButton(
                                          icon: Icons.volume_up_rounded,
                                          tooltip: l10n.listen,
                                          onPressed: () => AudioHelper().playWord(
                                            context,
                                            word: word,
                                          ),
                                        ),
                                        ],
                                      ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      meaning,
                                      style: TextStyle(
                                        color: context.palette.ink,
                                        fontSize: 18.sp,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Example and Streak Row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: FadeInUp(
                                  duration: const Duration(milliseconds: 500),
                                  child: _buildGlassContainer(
                                    child: Padding(
                                      padding: EdgeInsets.all(16.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.format_align_left, color: context.palette.ink.withValues(alpha: 0xB3 / 255), size: 16.sp),
                                              SizedBox(width: 6.w),
                                              Expanded(
                                                child: Text(
                                                  l10n.example,
                                                  style: TextStyle(color: context.palette.ink.withValues(alpha: 0xB3 / 255), fontSize: 12.sp, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 12.h),
                                          if (example != null && example.isNotEmpty)
                                            ...example.split('\n').map((line) {
                                              return Padding(
                                                padding: EdgeInsets.only(bottom: 8.h),
                                                child: Text(
                                                  line.startsWith('"') ? line : '"$line"',
                                                  style: TextStyle(
                                                    color: context.palette.ink.withValues(alpha: 0.9),
                                                    fontSize: 14.sp,
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                                ),
                                              );
                                            })
                                          else
                                            Text(
                                              l10n.noExample,
                                              style: TextStyle(color: context.palette.ink.withValues(alpha: 0x8A / 255), fontSize: 14.sp),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 16.w),
                              Expanded(
                                child: FadeInUp(
                                  duration: const Duration(milliseconds: 600),
                                  child: _buildGlassContainer(
                                    child: Padding(
                                      padding: EdgeInsets.all(16.w),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.local_fire_department, color: context.palette.ink.withValues(alpha: 0xB3 / 255), size: 16.sp),
                                              SizedBox(width: 6.w),
                                              Expanded(
                                                child: Text(
                                                  l10n.reviewStreak,
                                                  style: TextStyle(color: context.palette.ink.withValues(alpha: 0xB3 / 255), fontSize: 12.sp, fontWeight: FontWeight.bold),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 12.h),
                                          Row(
                                            children: [
                                              Text(
                                                streak.toString(),
                                                style: TextStyle(
                                                  color: context.palette.ink,
                                                  fontSize: 32.sp,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(width: 4.w),
                                              Text(
                                                "🔥",
                                                style: TextStyle(fontSize: 24.sp),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 8.h),
                                          Text(
                                            nextReviewText,
                                            style: TextStyle(
                                              color: context.palette.success,
                                              fontSize: 12.sp,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16.h),

                          // Câu mẫu và câu của người dùng
                          FadeInUp(
                            duration: const Duration(milliseconds: 650),
                            child: WordUsageSection(
                              cardId: card['card_id'] as int,
                              word: word,
                              meaning: meaning,
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Memory Level Card
                          FadeInUp(
                            duration: const Duration(milliseconds: 700),
                            child: _buildGlassContainer(
                              child: Padding(
                                padding: EdgeInsets.all(16.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            l10n.memoryLevel,
                                            style: TextStyle(color: context.palette.ink.withValues(alpha: 0xB3 / 255), fontSize: 12.sp, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                        Text(
                                          "$memoryLevel%",
                                          style: TextStyle(color: context.palette.success, fontSize: 12.sp, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12.h),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4.r),
                                      child: Stack(
                                        children: [
                                          Container(
                                            height: 8.h,
                                            width: double.infinity,
                                            color: context.palette.ink.withValues(alpha: 0.1),
                                          ),
                                          FractionallySizedBox(
                                            alignment: Alignment.centerLeft,
                                            widthFactor: memoryLevel / 100,
                                            child: Container(
                                              height: 8.h,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [Color(0xFFF97316), context.palette.success],
                                                ),
                                                borderRadius: BorderRadius.circular(4.r),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 24.h),

                          // Edit & Delete Buttons
                          FadeInUp(
                            duration: const Duration(milliseconds: 800),
                            child: Row(
                              children: [
                                Expanded(
                                  child: ButtonWidget.outline(
                                    title: l10n.edit,
                                    iconBefore: Icon(Icons.edit, color: context.palette.accentInk, size: 18.sp),
                                    color: context.palette.accent,
                                    onPressed: () => _handleEdit(context, card),
                                  ),
                                ),
                                SizedBox(width: 16.w),
                                Expanded(
                                  child: ButtonWidget.outline(
                                    title: l10n.delete,
                                    iconBefore: Icon(Icons.delete_outline, color: context.palette.danger, size: 18.sp),
                                    color: context.palette.danger,
                                    onPressed: () => _confirmDelete(context, card['card_id'] as int),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildGlassContainer({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: context.palette.card(0.08),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: context.palette.line(0.1),
          width: 1,
        ),
      ),
      child: child,
    );
  }

  Widget _buildBadge(String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: context.palette.successSurface,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: context.palette.success,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
