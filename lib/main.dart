import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:word_mate/app.dart';
import 'package:word_mate/core/index.dart';
import 'package:word_mate/injector.dart';

import 'package:word_mate/domain/entities/auto_backup.dart';
import 'package:word_mate/domain/repositories/app_settings_repository.dart';
import 'package:word_mate/domain/repositories/backup_repository.dart';
import 'package:word_mate/presentation/theme/appearance_cubit.dart';
import 'package:word_mate/presentation/views/startup_error_app.dart';
import 'package:word_mate/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
        const ['Dictionary data'], await rootBundle.loadString('assets/data/NOTICE.txt'));
    yield LicenseEntryWithLineBreaks(
        const ['Inter'], await rootBundle.loadString('assets/fonts/Inter-OFL.txt'));
  });

  // Configure dependencies
  await configureDependencies();
  // Ghi log mọi thay đổi state rất tốn (gồm cả danh sách từ), chỉ dùng khi phát triển
  if (kDebugMode) Bloc.observer = AppBlocObserver();

  await _launch();
}

Future<void>? _launching;

/// Đọc dữ liệu rồi mở app. Không đọc được thì hiện màn báo lỗi có nút thử lại,
/// thay vì kẹt mãi ở màn hình chờ.
///
/// [startFresh]: người dùng chọn không khôi phục bản tự sao lưu.
Future<void> _launch({bool startFresh = false}) =>
    _launching ??= _open(startFresh).whenComplete(() => _launching = null);

Future<void> _open(bool startFresh) async {
  try {
    // Check if user is registered
    final nickname = await injector<AppSettingsRepository>().getNickname();
    final isRegistered = nickname != null && nickname.isNotEmpty;
    if (!isRegistered && !startFresh) {
      // Từng có dữ liệu mà giờ trống: Android đã xoá file hỏng
      final backup = await _latestBackup();
      if (backup != null) {
        return runApp(StartupErrorApp(
          backup: backup,
          isMissing: true,
          onRestore: () => _restore(backup, isDamaged: false),
          onRetry: () => _launch(startFresh: true),
        ));
      }
    } else if (isRegistered &&
        !await injector<BackupRepository>().isDataHealthy() &&
        await _latestBackup() != null) {
      throw const FormatException('Damaged database content');
    }
    // Đọc giao diện trước khi vẽ để không nháy màu lúc mở app
    await injector<AppearanceCubit>().load();

    AppRouter.setupRouter(isRegistered: isRegistered);
  } catch (e, stackTrace) {
    debugPrint('Startup error: $e\n$stackTrace');
    final backup = await _latestBackup();
    return runApp(StartupErrorApp(
      backup: backup,
      onRestore: backup == null ? null : () => _restore(backup, isDamaged: true),
      onRetry: _launch,
    ));
  }
  runApp(const App());
}

Future<void> _restore(AutoBackup backup, {required bool isDamaged}) async {
  await injector<BackupRepository>().restoreAll(backup, isDamaged: isDamaged);
  await _launch();
}

Future<AutoBackup?> _latestBackup() async {
  try {
    return await injector<BackupRepository>().latestAutoBackup();
  } catch (e) {
    debugPrint('Backup list error: $e');
    return null;
  }
}
