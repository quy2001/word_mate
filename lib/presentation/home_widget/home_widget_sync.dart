import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:word_mate/common/constants.dart';
import 'package:word_mate/common/utils.dart';
import 'package:word_mate/core/utils/home_widget_channel.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/domain/repositories/home_repository.dart';
import 'package:word_mate/domain/services/widget_planner.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/home_widget/widget_art.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';

/// Đưa số liệu, từ vựng và hình của giao diện đang chọn ra widget ngoài màn
/// hình chính. Widget chỉ việc hiện, mọi chữ và phép tính đều làm ở đây.
class HomeWidgetSync {
  static const maxWords = 24;

  final AppSettingsRepository _settings;
  final HomeRepository _home;
  final AppearanceCubit _appearance;
  final HomeWidgetChannel _channel;
  final bool Function() _canDraw;
  Future<void> _queue = Future.value();
  Timer? _delay;
  String? _lastSent;

  HomeWidgetSync(this._settings, this._home, this._appearance, this._channel,
      {bool Function()? canDraw})
      : _canDraw = canDraw ?? _isInForeground;

  static bool _isInForeground() =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  /// Gọi sau khi học hoặc đổi cài đặt lúc app đang mở, để ảnh được vẽ xong từ
  /// trước khi rời app. Chờ một nhịp cho hiệu ứng trên màn hình chạy mượt.
  void syncSoon() {
    _delay?.cancel();
    _delay = Timer(const Duration(milliseconds: 600), sync);
  }

  /// Gọi khi mở app và khi rời app. Lúc rời app chỉ cập nhật số liệu và dùng ảnh
  /// đã có: vẽ ảnh khi app không còn trên màn hình làm Flutter sập (Android) hoặc
  /// bị hệ thống chặn (iOS).
  Future<void> sync() => _queue = _queue.then((_) async {
        _delay?.cancel();
        if (!_channel.isSupported) return;
        try {
          final directory = await _channel.directory();
          if (directory == null) return;
          final json = jsonEncode(await _buildPayload(DateTime.now(), Directory(directory)));
          if (json == _lastSent) return;
          await _channel.update(json);
          _lastSent = json;
        } catch (e) {
          debugPrint('Home widget sync error: $e');
        }
      });

  Future<Map<String, Object?>> _buildPayload(DateTime now, Directory directory) async {
    final l10n = lookupAppLocalizations(Locale(await _settings.getLocale() ?? 'vi'));
    final goal = await _settings.getDailyGoal() ?? Constants.defaultDailyGoal;
    final hasWords = await _home.getTotalWordsSaved() > 0;
    final days = WidgetPlanner.plan(
      now: now,
      dueTimestamps: await _home.getReviewTimestamps(),
      newWords: await _home.getNewWordQuota(),
      streak: await _home.getDayStreak(),
      studiedToday: await _home.hasStudiedToday(),
    );
    final words = await _home.getWidgetWords(maxWords);

    return {
      'looks': await _buildLooks(directory, days.first.learned, goal),
      'days': [
        for (final d in days)
          {
            'from': d.day.millisecondsSinceEpoch ~/ 1000,
            'progress': '${d.learned}/$goal',
            'label': l10n.wordsLearnedLabel,
            'due': !hasWords
                ? l10n.addFirstWord
                : (d.due > 0 ? l10n.widgetDue(d.due) : l10n.widgetNothingDue),
            'streakLabel': l10n.streakDays(d.streak),
            'action': d.due > 0 ? 'review' : 'home',
          },
      ],
      'wordTitle': l10n.phoneWidgetWord,
      'noWords': l10n.welcomeMessage,
      'words': [
        for (final w in words)
          {
            'id': w['card_id'],
            'word': w['word'],
            'ipa': w['ipa'] ?? '',
            'meaning': w['meaning'],
            'type': (w['type'] as String? ?? '').isEmpty
                ? ''
                : AppUtils.getLocalizedWordType(w['type'] as String, l10n),
          },
      ],
    };
  }

  /// Một giao diện cố định, hoặc bốn giao diện kèm giờ bắt đầu nếu tự đổi theo giờ.
  Future<List<Map<String, Object?>>> _buildLooks(Directory directory, int learned, int goal) async {
    final state = _appearance.state;
    final styles = state.followsClock ? AppStyle.clock : {0: state.style};
    final used = <String>{};

    Future<String> image(AppPalette palette, String shape, Size size, int count) async {
      final prefix = 'widget_v${WidgetArt.version}_${palette.style.name}_${shape}_';
      var name = '$prefix${count.clamp(0, goal)}_$goal.png';
      final file = File('${directory.path}/$name');
      if (!await file.exists()) {
        if (!_canDraw()) {
          name = await _closestImage(directory, prefix, count / goal);
          used.add(name);
          return name;
        }
        final bytes = await WidgetArt.render(palette, size, learned: count, goal: goal)
            .timeout(const Duration(seconds: 5));
        // Ghi xong mới đổi tên để widget không đọc phải ảnh dở dang
        final temp = await File('${file.path}.tmp').writeAsBytes(bytes, flush: true);
        await temp.rename(file.path);
      }
      used.add(name);
      return name;
    }

    final looks = <Map<String, Object?>>[];
    for (final MapEntry(key: hour, value: style) in styles.entries) {
      final p = AppPalette.of(style);
      looks.add({
        'fromHour': hour,
        'surface': _hex(style.hasScene ? p.card(1) : p.sheet),
        'ink': _hex(p.ink),
        'accent': _hex(p.accentLink),
        // Ảnh của hôm nay, và ảnh lúc chưa học từ nào cho những ngày sau
        'wide': await image(p, 'wide', WidgetArt.wide, learned),
        'wideEmpty': await image(p, 'wide', WidgetArt.wide, 0),
        'tall': await image(p, 'tall', WidgetArt.tall, learned),
        'tallEmpty': await image(p, 'tall', WidgetArt.tall, 0),
      });
    }
    await _deleteOldImages(directory, used);
    return looks;
  }

  /// Ảnh đã có gần với tiến độ hiện tại nhất. Chưa có ảnh nào của giao diện này
  /// thì báo lỗi để giữ nguyên widget, lần mở app sau sẽ vẽ.
  Future<String> _closestImage(Directory directory, String prefix, double progress) async {
    double distance(String name) {
      final [learned, goal] = name.substring(prefix.length, name.length - 4).split('_').map(int.parse).toList();
      return (learned / goal - progress).abs();
    }

    final names = [
      await for (final file in directory.list())
        if (file.uri.pathSegments.last case final name when name.startsWith(prefix) && name.endsWith('.png'))
          name,
    ];
    if (names.isEmpty) throw StateError('no image for $prefix');
    return names.reduce((a, b) => distance(b) < distance(a) ? b : a);
  }

  /// Giữ lại ảnh mà dữ liệu đang hiện còn dùng, tới lần cập nhật sau mới xoá.
  Future<void> _deleteOldImages(Directory directory, Set<String> used) async {
    await for (final file in directory.list()) {
      final name = file.uri.pathSegments.last;
      if (!name.startsWith('widget_') || used.contains(name)) continue;
      if (_lastSent?.contains(name) ?? false) continue;
      await file.delete();
    }
  }

  static String _hex(Color color) => '#${color.toARGB32().toRadixString(16).padLeft(8, '0')}';
}
