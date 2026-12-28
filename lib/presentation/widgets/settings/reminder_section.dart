import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/common/constants.dart';
import 'package:word_mate/domain/services/study_reminder.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/widgets/settings/settings_card.dart';

class ReminderSection extends StatefulWidget {
  const ReminderSection({super.key});

  @override
  State<ReminderSection> createState() => _ReminderSectionState();
}

class _ReminderSectionState extends State<ReminderSection> {
  final _reminder = injector<StudyReminder>();
  late final AppLifecycleListener _lifecycle;
  int? _minute;
  bool _isBlocked = false;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    // Người dùng có thể vừa đổi quyền thông báo trong cài đặt của máy.
    _lifecycle = AppLifecycleListener(onResume: _load);
    _load();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final minute = await _reminder.getTime();
    var isBlocked = false;
    if (minute != null) {
      try {
        isBlocked = !await _reminder.hasPermission();
      } catch (_) {}
    }
    if (!mounted || _isBusy) return;
    setState(() {
      _minute = minute;
      _isBlocked = isBlocked;
    });
  }

  Future<void> _save(int? minute) async {
    if (_isBusy) return;
    final previous = _minute;
    setState(() {
      _isBusy = true;
      _minute = minute;
    });
    var isAllowed = true;
    var hasFailed = false;
    try {
      if (minute == null) {
        await _reminder.disable();
      } else {
        isAllowed = await _reminder.enable(minute);
      }
    } catch (_) {
      hasFailed = true;
    }
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      if (!isAllowed || hasFailed) _minute = previous;
      _isBlocked = !isAllowed;
    });
    if (hasFailed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.reminderFailed)),
      );
    }
  }

  Future<void> _pickTime(int current) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked != null) await _save(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final minute = _minute;

    return SettingsCard(
      children: [
        MergeSemantics(
          child: SettingsRow(
            icon: Icons.notifications_active_rounded,
            title: l10n.dailyReminder,
            subtitle: l10n.reminderOff,
            trailing: Switch(
              value: minute != null,
              activeThumbColor: context.palette.onAccent,
              activeTrackColor: context.palette.accentStrong,
              onChanged: (on) => _save(on ? Constants.defaultReminderMinute : null),
            ),
          ),
        ),
        if (minute != null)
          SettingsRow(
            icon: Icons.schedule_rounded,
            title: l10n.reminderTime,
            trailing: Text(
              TimeOfDay(hour: minute ~/ 60, minute: minute % 60).format(context),
              style: TextStyle(
                color: context.palette.accentIcon,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            onTap: () => _pickTime(minute),
          ),
        if (_isBlocked)
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 14.h),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.reminderDenied,
                style: TextStyle(color: context.palette.dangerText, fontSize: 13.sp),
              ),
            ),
          ),
      ],
    );
  }
}
