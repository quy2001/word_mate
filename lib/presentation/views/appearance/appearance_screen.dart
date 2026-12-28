import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/motion/style_reveal.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/theme/home_layout.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';
import 'package:word_mate/presentation/theme/style_labels.dart';
import 'package:word_mate/presentation/views/appearance/phone_widget_section.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/widgets/settings/settings_card.dart';

/// Chọn giao diện của app và sắp xếp widget trên trang chủ.
class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AppearanceScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<AppearanceCubit>();
    final side = context.sidePadding(20.w, ContentWidth.wide);
    // Màn rộng thì bốn cảnh nằm trên một hàng
    final perRow = context.columns(ContentWidth.wide, minWidth: 145, gap: 12) >= 4 ? 4 : 2;
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<AppearanceCubit, AppearanceState>(
            builder: (context, state) => Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(side - 4.w, 8.h, side, 8.h),
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: l10n.goBack,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          l10n.appearance,
                          style: HomeCard.titleStyle(context)
                              .copyWith(fontSize: 22.sp),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: side),
                        sliver: SliverList.list(
                          children: [
                            SizedBox(height: 8.h),
                            Text(l10n.styleSection, style: HomeCard.titleStyle(context)),
                            SizedBox(height: 12.h),
                            _StyleTile(style: AppStyle.classic, selected: state.style),
                            for (var first = 0; first < AppStyle.scenes.length; first += perRow) ...[
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  for (final (i, style) in AppStyle.scenes.skip(first).take(perRow).indexed) ...[
                                    if (i > 0) SizedBox(width: 12.w),
                                    Expanded(child: _StyleTile(style: style, selected: state.style)),
                                  ],
                                ],
                              ),
                            ],
                            SizedBox(height: 12.h),
                            SettingsCard(
                              children: [
                                SettingsRow(
                                  icon: Icons.schedule_rounded,
                                  title: l10n.followClock,
                                  subtitle: l10n.followClockHint,
                                  onTap: () => cubit.setFollowsClock(!state.followsClock),
                                  trailing: _PaletteSwitch(
                                    value: state.followsClock,
                                    onChanged: cubit.setFollowsClock,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 26.h),
                            Text(l10n.homeWidgets, style: HomeCard.titleStyle(context)),
                            SizedBox(height: 4.h),
                            Text(
                              state.style.hasScene
                                  ? '${l10n.homeWidgetsHint} ${l10n.homeWidgetsScene}'
                                  : l10n.homeWidgetsHint,
                              style: HomeCard.noteStyle(context),
                            ),
                            SizedBox(height: 12.h),
                          ],
                        ),
                      ),
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: side),
                        sliver: SliverReorderableList(
                          itemCount: state.layout.order.length,
                          onReorderItem: cubit.moveWidget,
                          proxyDecorator: (child, _, __) => Material(color: Colors.transparent, child: child),
                          itemBuilder: (context, i) {
                            final type = state.layout.order[i];
                            return _WidgetRow(
                              key: ValueKey(type),
                              index: i,
                              type: type,
                              isOn: !state.layout.hidden.contains(type),
                              onToggle: () => cubit.toggleWidget(type),
                            );
                          },
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 4.h),
                          child: Center(
                            child: TextButton.icon(
                              onPressed: state.layout == HomeLayout.defaultFor(scene: state.style.hasScene)
                                  ? null
                                  : cubit.resetLayout,
                              style: TextButton.styleFrom(
                                foregroundColor: context.palette.accentLink,
                                disabledForegroundColor: context.palette.ink.withValues(alpha: 0.35),
                              ),
                              icon: Icon(Icons.restart_alt_rounded, size: 18.sp),
                              label: Text(l10n.homeWidgetsReset, style: TextStyle(fontSize: 14.sp)),
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(side, 18.h, side, 32.h + MediaQuery.paddingOf(context).bottom),
                          child: const PhoneWidgetSection(),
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
    );
  }
}

class _PaletteSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PaletteSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Switch(
        value: value,
        onChanged: onChanged,
        activeThumbColor: context.palette.onAccent,
        activeTrackColor: context.palette.accentStrong,
      );
}

/// Ô xem trước một giao diện, vẽ bằng chính màu và cảnh của giao diện đó.
class _StyleTile extends StatelessWidget {
  final AppStyle style;
  final AppStyle selected;

  const _StyleTile({required this.style, required this.selected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = AppPalette.of(style);
    final isSelected = style == selected;
    return Semantics(
      button: true,
      selected: isSelected,
      child: GestureDetector(
        onTap: () {
          final cubit = context.read<AppearanceCubit>();
          HapticFeedback.selectionClick();
          if (isSelected) {
            cubit.selectStyle(style);
          } else {
            StyleReveal.run(context, () => cubit.selectStyle(style));
          }
        },
        child: Pressable(
          child: Container(
          height: style.hasScene ? 176.h : 96.h,
          clipBehavior: Clip.antiAlias,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            border: Border.all(
              color: isSelected ? context.palette.accentInk : context.palette.line(0.15),
              width: isSelected ? 3 : 1,
            ),
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22.r),
            gradient: LinearGradient(
              colors: look.background,
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              if (style.hasScene)
                Expanded(
                  child: SizedBox(
                    width: double.infinity,
                    child: SceneView(style: style, learned: 7, goal: 10, animate: false),
                  ),
                )
              else
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 0),
                    child: Row(
                      children: [
                        for (var i = 0; i < 3; i++) ...[
                          if (i > 0) SizedBox(width: 8.w),
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                color: look.card(0.1),
                                borderRadius: BorderRadius.circular(10.r),
                                border: Border.all(color: look.line(0.14)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        style.label(l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: look.ink,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (isSelected) Icon(Icons.check_circle_rounded, color: look.accentInk, size: 20.sp),
                  ],
                ),
              ),
            ],
          ),
          ),
        ),
      ),
    );
  }
}

class _WidgetRow extends StatelessWidget {
  final int index;
  final HomeWidgetType type;
  final bool isOn;
  final VoidCallback onToggle;

  const _WidgetRow({
    super.key,
    required this.index,
    required this.type,
    required this.isOn,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: SettingsCard(
        children: [
          SettingsRow(
            icon: type.icon,
            title: type.label(AppLocalizations.of(context)!),
            onTap: onToggle,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PaletteSwitch(value: isOn, onChanged: (_) => onToggle()),
                ReorderableDragStartListener(
                  index: index,
                  child: Padding(
                    padding: EdgeInsets.all(10.w),
                    child: Icon(Icons.drag_indicator_rounded, color: palette.ink.withValues(alpha: 0.6), size: 24.sp),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
