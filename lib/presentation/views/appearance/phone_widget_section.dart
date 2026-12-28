import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/core/utils/home_widget_channel.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/home_widget/home_widget_sync.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';
import 'package:word_mate/presentation/widgets/settings/settings_card.dart';

/// Giới thiệu widget ngoài màn hình chính. Android thêm được ngay từ app; iOS
/// không cho phép nên chỉ hướng dẫn.
class PhoneWidgetSection extends StatefulWidget {
  const PhoneWidgetSection({super.key});

  @override
  State<PhoneWidgetSection> createState() => _PhoneWidgetSectionState();
}

class _PhoneWidgetSectionState extends State<PhoneWidgetSection> {
  final _channel = injector<HomeWidgetChannel>();
  bool _canPin = false;

  @override
  void initState() {
    super.initState();
    _checkPin();
  }

  Future<void> _checkPin() async {
    if (!_channel.isSupported) return;
    try {
      final canPin = await _channel.canPin();
      if (mounted) setState(() => _canPin = canPin);
    } catch (e) {
      debugPrint('Home widget pin check error: $e');
    }
  }

  Future<void> _pin(PhoneWidget widget) async {
    // Gửi dữ liệu trước để widget vừa thêm có nội dung ngay
    await injector<HomeWidgetSync>().sync();
    try {
      await _channel.pin(widget);
    } catch (e) {
      debugPrint('Home widget pin error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_channel.isSupported) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final guide = defaultTargetPlatform == TargetPlatform.iOS
        ? l10n.phoneWidgetAddIos
        : l10n.phoneWidgetAddAndroid;
    Widget row(PhoneWidget widget, IconData icon, String title, String subtitle) => SettingsRow(
          icon: icon,
          title: title,
          subtitle: subtitle,
          onTap: _canPin ? () => _pin(widget) : null,
          trailing: _canPin
              ? Icon(Icons.add_circle_outline_rounded, color: context.palette.accentLink, size: 24.sp)
              : null,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.phoneWidgets, style: HomeCard.titleStyle(context)),
        SizedBox(height: 4.h),
        Text(
          _canPin ? l10n.phoneWidgetsHint : '${l10n.phoneWidgetsHint} $guide',
          style: HomeCard.noteStyle(context),
        ),
        SizedBox(height: 12.h),
        SettingsCard(
          children: [
            row(PhoneWidget.today, Icons.local_florist_outlined, l10n.phoneWidgetToday, l10n.phoneWidgetTodayHint),
            row(PhoneWidget.word, Icons.translate_rounded, l10n.phoneWidgetWord, l10n.phoneWidgetWordHint),
          ],
        ),
      ],
    );
  }
}
