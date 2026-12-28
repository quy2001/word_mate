import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:word_mate/domain/entities/auto_backup.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/app_style.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/widgets/load_error_view.dart';

/// Hiện thay cho app khi không mở được dữ liệu, hoặc dữ liệu đã mất mà còn bản
/// tự sao lưu. Ngôn ngữ theo máy, vì ngôn ngữ đã chọn cũng nằm trong dữ liệu đó.
class StartupErrorApp extends StatelessWidget {
  final AutoBackup? backup;

  /// Dữ liệu trống thay vì hỏng: [onRetry] là bắt đầu lại từ đầu.
  final bool isMissing;
  final Future<void> Function()? onRestore;
  final VoidCallback onRetry;

  const StartupErrorApp({
    super.key,
    required this.onRetry,
    this.backup,
    this.onRestore,
    this.isMissing = false,
  });

  @override
  Widget build(BuildContext context) => ScreenFit(
        child: MaterialApp(
          title: 'Word Mate',
          theme: AppPalette.of(AppStyle.classic).themeData,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: GradientBackground(
                child: SafeArea(
                  child: switch ((backup, onRestore)) {
                    (final backup?, final onRestore?) => _RestoreView(
                        backup: backup, isMissing: isMissing, onRestore: onRestore, onRetry: onRetry),
                    _ => LoadErrorView(message: AppLocalizations.of(context)!.startupFailed, onRetry: onRetry),
                  },
                ),
              ),
            ),
          ),
        ),
      );
}

class _RestoreView extends StatefulWidget {
  final AutoBackup backup;
  final bool isMissing;
  final Future<void> Function() onRestore;
  final VoidCallback onRetry;

  const _RestoreView({
    required this.backup,
    required this.isMissing,
    required this.onRestore,
    required this.onRetry,
  });

  @override
  State<_RestoreView> createState() => _RestoreViewState();
}

class _RestoreViewState extends State<_RestoreView> {
  bool _isBusy = false;
  bool _hasFailed = false;

  Future<void> _restore() async {
    setState(() {
      _isBusy = true;
      _hasFailed = false;
    });
    try {
      await widget.onRestore();
    } catch (e) {
      debugPrint('Restore error: $e');
      _hasFailed = true;
    }
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final time = DateFormat.yMd(l10n.localeName).add_Hm().format(widget.backup.time);
    final words = widget.backup.words;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.settings_backup_restore_rounded, color: palette.accentIcon, size: 56.sp),
            SizedBox(height: 16.h),
            Text(
              widget.isMissing ? l10n.startupMissing(time, words) : l10n.startupDamaged(time, words),
              textAlign: TextAlign.center,
              style: TextStyle(color: palette.ink, fontSize: 16.sp, height: 1.5),
            ),
            if (_hasFailed) ...[
              SizedBox(height: 12.h),
              Text(
                l10n.restoreFailed,
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.warning, fontSize: 14.sp),
              ),
            ],
            SizedBox(height: 24.h),
            FilledButton(
              onPressed: _isBusy ? null : _restore,
              style: FilledButton.styleFrom(
                backgroundColor: palette.accentStrong,
                foregroundColor: palette.onAccent,
                minimumSize: const Size(200, 48),
              ),
              child: _isBusy
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.restoreBackup),
            ),
            SizedBox(height: 8.h),
            TextButton(
              onPressed: _isBusy ? null : widget.onRetry,
              style: TextButton.styleFrom(foregroundColor: palette.ink, minimumSize: const Size(120, 48)),
              child: Text(widget.isMissing ? l10n.startFresh : l10n.retry),
            ),
            if (widget.isMissing)
              Text(
                l10n.startFreshHint,
                textAlign: TextAlign.center,
                style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 13.sp),
              ),
          ],
        ),
      ),
    );
  }
}
