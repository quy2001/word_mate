import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/domain/usecases/save_daily_goal_usecase.dart';
import 'package:word_mate/domain/usecases/save_user_profile_usecase.dart';
import 'package:word_mate/gen/assets.gen.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/presentation/home_widget/home_widget_sync.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/views/home/bloc/home_bloc.dart';
import 'package:word_mate/presentation/views/home/bloc/home_event.dart';
import 'package:word_mate/presentation/widgets/register/avatar_option.dart';
import 'package:word_mate/presentation/widgets/settings/backup_section.dart';
import 'package:word_mate/presentation/theme/style_labels.dart';
import 'package:word_mate/presentation/views/appearance/appearance_screen.dart';
import 'package:word_mate/presentation/widgets/settings/language_menu.dart';
import 'package:word_mate/presentation/widgets/settings/reminder_section.dart';
import 'package:word_mate/presentation/widgets/settings/settings_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _nickname = '';
  String _avatarPath = Assets.images.fox.path;
  int _dailyGoal = 10;

  final List<String> _avatars = [
    Assets.images.fox.path,
    Assets.images.moon.path,
    Assets.images.octopus.path,
    Assets.images.thunder.path,
    Assets.images.darts.path,
    Assets.images.books.path,
  ];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final repo = injector<AppSettingsRepository>();
    final nickname = await repo.getNickname();
    final avatar = await repo.getAvatar();
    final goal = await repo.getDailyGoal();
    if (mounted) {
      setState(() {
        _nickname = nickname ?? '';
        _avatarPath = avatar ?? Assets.images.fox.path;
        _dailyGoal = goal ?? 10;
      });
    }
  }

  Future<void> _updateGoal(int newGoal) async {
    if (newGoal < 1 || newGoal > Constants.maxDailyGoal) return;
    setState(() => _dailyGoal = newGoal);
    await injector<SaveDailyGoalUseCase>()(SaveDailyGoalParams(goal: newGoal));
    injector<HomeWidgetSync>().syncSoon();
    if (mounted) {
      try {
        context.read<HomeBloc>().add(LoadHomeDataEvent());
      } catch (_) {}
    }
  }

  void _showEditProfileBottomSheet() {
    final l10n = AppLocalizations.of(context)!;
    final textController = TextEditingController(text: _nickname);
    String tempAvatar = _avatarPath;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: context.palette.sheet,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
                border: Border(
                  top: BorderSide(
                    color: context.palette.line(0.18),
                    width: 1.2,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    blurRadius: 30,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: context.palette.fill(0.3),
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      l10n.chooseAvatar,
                      style: TextStyle(
                        color: context.palette.ink,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Wrap(
                      spacing: 14.w,
                      runSpacing: 14.h,
                      alignment: WrapAlignment.center,
                      children: _avatars.map((av) {
                        final isSel = av == tempAvatar;
                        return AvatarOption(
                          path: av,
                          isSelected: isSel,
                          onTap: () => setModalState(() => tempAvatar = av),
                          child: Container(
                            width: 60.w,
                            height: 60.w,
                            padding: EdgeInsets.all(8.w),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSel
                                  ? context.palette.accent.withValues(alpha: 0.25)
                                  : context.palette.fill(0.05),
                              border: Border.all(
                                color: isSel
                                    ? context.palette.accent
                                    : context.palette.line(0.15),
                                width: isSel ? 2 : 1,
                              ),
                            ),
                            child: Image.asset(av),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 24.h),
                    TextField(
                      controller: textController,
                      style: TextStyle(color: context.palette.ink, fontSize: 16.sp),
                      decoration: InputDecoration(
                        hintText: l10n.nicknameHint,
                        hintStyle: TextStyle(
                          color: context.palette.ink.withValues(alpha: 0.65),
                          fontSize: 15.sp,
                        ),
                        filled: true,
                        fillColor: context.palette.fill(0.06),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16.r),
                          borderSide: BorderSide(
                            color: context.palette.line(0.15),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Semantics(
                      button: true,
                      child: GestureDetector(
                      onTap: () async {
                        final newNick = textController.text.trim();
                        if (newNick.isEmpty) return;
                        await injector<SaveUserProfileUseCase>()(
                          SaveUserProfileParams(
                            nickname: newNick,
                            avatarPath: tempAvatar,
                          ),
                        );
                        if (mounted) {
                          setState(() {
                            _nickname = newNick;
                            _avatarPath = tempAvatar;
                          });
                          try {
                            context.read<HomeBloc>().add(LoadHomeDataEvent());
                          } catch (_) {}
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Container(
                        width: double.infinity,
                        height: 48.h,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [context.palette.accentStrong, context.palette.accentDeep],
                          ),
                          borderRadius: BorderRadius.circular(24.r),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.save,
                          style: TextStyle(
                            color: context.palette.onAccent,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.sidePadding(20.w, ContentWidth.page)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 16.h),

            // Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settings,
                    style: TextStyle(
                      color: context.palette.ink,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                const LanguageMenu(),
              ],
            ),
            SizedBox(height: 24.h),

            // Profile Card
            _buildSectionTitle(l10n.profile),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: context.palette.card(0.06),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: context.palette.line(0.1),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56.w,
                    height: 56.w,
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.palette.accent.withValues(alpha: 0.2),
                      border: Border.all(
                        color: context.palette.accent,
                        width: 1.5,
                      ),
                    ),
                    child: Image.asset(_avatarPath),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _nickname.isEmpty ? l10n.defaultNickname : _nickname,
                          style: TextStyle(
                            color: context.palette.ink,
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          l10n.wordMateLearner,
                          style: TextStyle(
                            color: context.palette.ink.withValues(alpha: 0.65),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_rounded, color: context.palette.accentInk, size: 22.sp),
                    tooltip: l10n.edit,
                    onPressed: _showEditProfileBottomSheet,
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            // Giao diện
            _buildSectionTitle(l10n.styleSection),
            SizedBox(height: 12.h),
            SettingsCard(
              children: [
                SettingsRow(
                  icon: Icons.palette_outlined,
                  title: l10n.appearance,
                  subtitle: context.palette.style.label(l10n),
                  onTap: () => AppearanceScreen.open(context),
                  trailing: Icon(
                    Icons.chevron_right_rounded,
                    color: context.palette.ink.withValues(alpha: 0.6),
                    size: 24.sp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24.h),

            // Daily Goal Section
            _buildSectionTitle(l10n.todaysGoal),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: context.palette.card(0.06),
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(
                  color: context.palette.line(0.1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.targetWordsPerDay,
                          style: TextStyle(
                            color: context.palette.ink,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                        decoration: BoxDecoration(
                          color: context.palette.accent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Text(
                          '$_dailyGoal ${l10n.wordsPerDay(_dailyGoal)}',
                          style: TextStyle(
                            color: context.palette.accentInk,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    l10n.dailyGoalHint,
                    style: TextStyle(
                      color: context.palette.ink.withValues(alpha: 0.65),
                      fontSize: 13.sp,
                    ),
                  ),
                  SizedBox(height: 14.h),
                  Wrap(
                    spacing: 10.w,
                    runSpacing: 10.h,
                    // Mục tiêu tự chỉnh (vd 35) vẫn hiện trong danh sách
                    children: ({...Constants.dailyGoalOptions, _dailyGoal}.toList()..sort()).map((g) {
                      final isSelected = g == _dailyGoal;
                      return Semantics(
                        button: true,
                        selected: isSelected,
                        child: GestureDetector(
                        onTap: () => _updateGoal(g),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 11.h),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? context.palette.accentStrong
                                : context.palette.fill(0.08),
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: isSelected
                                  ? context.palette.accentStrong
                                  : context.palette.line(0.12),
                            ),
                          ),
                          // Chữ nằm giữa nút, nút vừa bằng nội dung
                          child: Center(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: Text(
                              '$g',
                              style: TextStyle(
                                color: isSelected ? context.palette.onAccent : context.palette.ink,
                                fontSize: 14.sp,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            SizedBox(height: 24.h),

            const ReminderSection(),
            SizedBox(height: 24.h),

            _buildSectionTitle(l10n.yourData),
            SizedBox(height: 12.h),
            const BackupSection(),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () => showLicensePage(context: context, applicationName: 'Word Mate'),
              child: Text(
                l10n.dictionarySource,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 12.sp),
              ),
            ),
            SizedBox(height: 120.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 4.w,
          height: 20.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [context.palette.accent, context.palette.accentDeep],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(2.r),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Text(
          title,
          style: TextStyle(
            color: context.palette.ink,
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        ),
      ],
    );
  }
}
