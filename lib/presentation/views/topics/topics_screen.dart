import 'dart:math';
import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_bloc.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_event.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_state.dart';
import 'package:word_mate/presentation/views/home/bloc/home_bloc.dart';
import 'package:word_mate/presentation/views/home/bloc/home_event.dart';
import 'package:word_mate/presentation/widgets/add_word/sheet_error_text.dart';
import 'package:word_mate/presentation/widgets/load_error_view.dart';
import 'package:word_mate/presentation/widgets/topics/add_topic_card.dart';
import 'package:word_mate/presentation/widgets/topics/topic_card.dart';
import 'package:word_mate/presentation/widgets/topics/wiggle_wrapper.dart';
import 'package:word_mate/presentation/views/word_packs/word_packs_screen.dart';
import 'package:word_mate/presentation/widgets/word_packs/word_pack_tile.dart';

class TopicsView extends StatelessWidget {
  const TopicsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _TopicsViewContent();
  }
}

class _TopicsViewContent extends StatefulWidget {
  const _TopicsViewContent();

  @override
  State<_TopicsViewContent> createState() => _TopicsViewContentState();
}

class _TopicsViewContentState extends State<_TopicsViewContent> {
  // TopicsBloc sống lâu hơn tab này nên phải hiện lại từ khoá đang lọc
  late final TextEditingController _searchController = TextEditingController(
    text: context.read<TopicsBloc>().state.searchQuery,
  );
  bool _isEditMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      // Không ở chế độ sửa thì nhường cú chạm để đóng bàn phím
      onTap: _isEditMode ? () => setState(() => _isEditMode = false) : null,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.grid)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 16.h),
          // Search Input
          Container(
            decoration: BoxDecoration(
              color: context.palette.fill(0.06),
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(
                color: context.palette.line(0.12),
                width: 1,
              ),
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                context.read<TopicsBloc>().add(SearchTopicsEvent(value));
              },
              style: TextStyle(color: context.palette.ink, fontSize: 16.sp),
              decoration: InputDecoration(
                hintText: l10n.searchTopics,
                hintStyle: TextStyle(
                  color: context.palette.ink.withValues(alpha: 0.65),
                  fontSize: 16.sp,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: context.palette.ink.withValues(alpha: 0.4),
                  size: 20.sp,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 14.h),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          WordPackTile(
            icon: Icons.auto_stories_rounded,
            title: l10n.wordPacks,
            note: l10n.wordPacksHint,
            onTap: () async {
              setState(() => _isEditMode = false);
              final topicsBloc = context.read<TopicsBloc>();
              final homeBloc = context.read<HomeBloc>();
              final added = await Navigator.of(context).push(WordPacksScreen.route());
              if (added != true || topicsBloc.isClosed) return;
              topicsBloc.add(LoadTopicsEvent());
              homeBloc.add(LoadHomeDataEvent());
            },
          ),
          SizedBox(height: 16.h),

          // Grid List
          Expanded(
            child: BlocBuilder<TopicsBloc, TopicsState>(
              builder: (context, state) {
                if (state.status == TopicsStatus.loading && state.topics.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(color: context.palette.accent),
                  );
                }

                if (state.status == TopicsStatus.error) {
                  return LoadErrorView(
                    message: l10n.failedToLoadTopics,
                    onRetry: () => context.read<TopicsBloc>().add(LoadTopicsEvent()),
                  );
                }

                final topicsCount = state.topics.length;
                return GridView.builder(
                  physics: const BouncingScrollPhysics(),
                  // Chừa chỗ cho thanh menu nổi hoặc bàn phím che hàng cuối
                  padding: EdgeInsets.only(bottom: max(120.h, MediaQuery.viewInsetsOf(context).bottom + 16.h)),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: context.columns(ContentWidth.grid, minWidth: 165, atLeast: 2),
                    mainAxisSpacing: 16.h,
                    crossAxisSpacing: 16.w,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: topicsCount + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Entrance(
                        fade: false,
                        child: Pressable(child: AddTopicCard(onTap: () => _showTopicDialog(context))),
                      );
                    }

                    // Shift indices by 1 for actual topics
                    final topicIndex = index - 1;
                    final topic = state.topics[topicIndex];
                    final rawName = topic['name'] as String;
                    final topicId = topic['topic_id'] as int;
                    final name = AppUtils.getLocalizedTopicName(
                      topicId: topicId,
                      rawName: rawName,
                      l10n: l10n,
                    );
                    final wordCount = topic['word_count'] as int? ?? 0;
                    final colorHex = topic['color_hex'] as String? ?? '#9E5DF2';
                    final themeColor = Color(int.parse(colorHex.replaceFirst('#', '0xFF')));

                    return Entrance(
                      index: index,
                      fade: false,
                      child: Pressable(
                        child: WiggleWrapper(
                      animate: _isEditMode && topicId != -1,
                      child: TopicCard(
                        name: name,
                        wordCount: wordCount,
                        themeColor: themeColor,
                        isEditMode: _isEditMode && topicId != -1,
                        onLongPress: () {
                          if (!_isEditMode) {
                            HapticFeedback.mediumImpact();
                            setState(() {
                              _isEditMode = true;
                            });
                          }
                        },
                        onTap: () async {
                          if (_isEditMode) {
                            setState(() {
                              _isEditMode = false;
                            });
                          } else {
                            await context.push(
                              '/topic-words',
                              extra: {
                                'topicId': topicId,
                                'topicName': name,
                              },
                            );
                            if (context.mounted) {
                              try {
                                context.read<TopicsBloc>().add(LoadTopicsEvent());
                              } catch (_) {}
                              try {
                                context.read<HomeBloc>().add(LoadHomeDataEvent());
                              } catch (_) {}
                            }
                          }
                        },
                        onEdit: topicId == -1
                            ? null
                            : () {
                                setState(() => _isEditMode = false);
                                _showTopicDialog(
                                  context,
                                  topicId: topicId,
                                  rawName: rawName,
                                  displayName: name,
                                  colorHex: colorHex,
                                );
                              },
                        onDelete: topicId == -1 ? null : () {
                          _showDeleteConfirmationDialog(context, topicId, name);
                        },
                      ),
                      ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

  void _showDeleteConfirmationDialog(
      BuildContext blocContext, int topicId, String topicName) {
    final l10n = AppLocalizations.of(blocContext)!;
    showDialog(
      context: blocContext,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: context.sidePadding(32.w, ContentWidth.form)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: context.palette.sheet,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(
                  color: context.palette.line(0.18),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: const Color(0xFFFF4D4D),
                        size: 24.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        l10n.deleteTopic,
                        style: TextStyle(
                          color: context.palette.ink,
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    l10n.deleteTopicConfirm(topicName),
                    style: TextStyle(
                      color: context.palette.ink.withValues(alpha: 0.7),
                      fontSize: 14.sp,
                      height: 1.5,
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.of(dialogContext).pop(),
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: context.palette.line(0.12),
                              ),
                              color: context.palette.fill(0.02),
                            ),
                            child: Center(
                              child: Text(
                                l10n.cancel,
                                style: TextStyle(
                                  color: context.palette.ink,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            blocContext
                                .read<TopicsBloc>()
                                .add(DeleteTopicEvent(topicId));
                            Navigator.of(dialogContext).pop();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16.r),
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFF5E5E),
                                  Color(0xFFFF3333),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF3333)
                                      .withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                l10n.delete,
                                style: TextStyle(
                                  color: context.palette.onAccent,
                                  fontSize: 15.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Tạo chủ đề mới, hoặc sửa chủ đề nếu có [topicId].
  void _showTopicDialog(
    BuildContext blocContext, {
    int? topicId,
    String? rawName,
    String? displayName,
    String? colorHex,
  }) {
    final isEditing = topicId != null;
    final l10n = AppLocalizations.of(blocContext)!;
    final controller = TextEditingController(text: displayName);
    String selectedColorHex = colorHex ?? '#9E5DF2'; // Default purple color
    bool isNameTaken = false;

    showDialog(
      context: blocContext,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.symmetric(horizontal: context.sidePadding(24.w, ContentWidth.form)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: context.palette.sheet,
                borderRadius: BorderRadius.circular(28.r),
                border: Border.all(
                  color: context.palette.line(0.18),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 30,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: StatefulBuilder(
                builder: (context, setState) {
                  final List<String> colorsHex = [
                    '#9E5DF2', // Purple
                    '#2FE3D6', // Teal
                    '#FFB82E', // Yellow
                    '#338BFF', // Blue
                    '#FF5E99', // Pink
                    '#FF6B6B', // Terracotta
                  ];

                  Color hexToColor(String hex) {
                    return Color(int.parse(hex.replaceFirst('#', '0xFF')));
                  }

                  return SingleChildScrollView(
                    child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Row(
                        children: [
                          Text(
                            isEditing ? l10n.editTopic : l10n.newTopic,
                            style: TextStyle(
                              color: context.palette.ink,
                              fontSize: 22.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            '✨',
                            style: TextStyle(fontSize: 20.sp),
                          ),
                        ],
                      ),
                      SizedBox(height: 20.h),

                      // Label Topic Name
                      Text(
                        l10n.topicName,
                        style: TextStyle(
                          color: context.palette.ink.withValues(alpha: 0.7),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // Input Field
                      Container(
                        decoration: BoxDecoration(
                          color: context.palette.fill(0.05),
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: context.palette.line(0.12),
                            width: 1,
                          ),
                        ),
                        child: TextField(
                          controller: controller,
                          autofocus: true,
                          onChanged: (_) {
                            if (isNameTaken) setState(() => isNameTaken = false);
                          },
                          style: TextStyle(color: context.palette.ink, fontSize: 16.sp),
                          decoration: InputDecoration(
                            hintText: l10n.topicNameHint,
                            hintStyle: TextStyle(
                              color: context.palette.ink.withValues(alpha: 0.65),
                              fontSize: 15.sp,
                            ),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                          ),
                        ),
                      ),
                      if (isNameTaken)
                        Padding(
                          padding: EdgeInsets.only(top: 8.h),
                          child: SheetErrorText(l10n.topicNameTaken),
                        ),
                      SizedBox(height: 20.h),

                      // Label Color Picker
                      Text(
                        l10n.chooseThemeColor,
                        style: TextStyle(
                          color: context.palette.ink.withValues(alpha: 0.7),
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 12.h),

                      // Colors Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: colorsHex.map((hex) {
                          final isSelected = selectedColorHex.toUpperCase() == hex;
                          final color = hexToColor(hex);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedColorHex = hex;
                              });
                            },
                            child: Container(
                              width: 38.w,
                              height: 38.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(color: context.palette.ink, width: 2.w)
                                    : null,
                              ),
                              padding: isSelected
                                  ? EdgeInsets.all(3.w)
                                  : EdgeInsets.zero,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      SizedBox(height: 28.h),

                      // Buttons Row
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => Navigator.of(dialogContext).pop(),
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: context.palette.line(0.12),
                                  ),
                                  color: context.palette.fill(0.02),
                                ),
                                child: Center(
                                  child: Text(
                                    l10n.cancel,
                                    style: TextStyle(
                                      color: context.palette.ink,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final name = controller.text.trim();
                                if (name.isNotEmpty) {
                                  final bloc = blocContext.read<TopicsBloc>();
                                  if (name != displayName &&
                                      await bloc.isNameTaken(name, exceptId: topicId)) {
                                    if (context.mounted) setState(() => isNameTaken = true);
                                    return;
                                  }
                                  if (!dialogContext.mounted) return;
                                  bloc.add(
                                        isEditing
                                            ? UpdateTopicEvent(
                                                topicId,
                                                // Tên không đổi thì giữ tên gốc để
                                                // chủ đề mặc định vẫn được dịch
                                                name == displayName ? rawName! : name,
                                                colorHex: selectedColorHex,
                                              )
                                            : AddTopicEvent(
                                                name,
                                                colorHex: selectedColorHex,
                                              ),
                                      );
                                  Navigator.of(dialogContext).pop();
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16.r),
                                  gradient: LinearGradient(
                                    colors: [
                                      context.palette.dialogButtonColors.first,
                                      context.palette.dialogButtonColors.last,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: context.palette.dialogButtonColors.last
                                          .withValues(alpha: 0.3),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    isEditing ? l10n.save : l10n.createTopic,
                                    style: TextStyle(
                                      color: context.palette.onAccent,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
