import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/core/utils/csv_file_service.dart';
import 'package:word_mate/domain/entities/auto_backup.dart';
import 'package:word_mate/domain/entities/backup_card.dart';
import 'package:word_mate/domain/repositories/backup_repository.dart';
import 'package:word_mate/domain/services/vocabulary_csv.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/views/home/bloc/home_bloc.dart';
import 'package:word_mate/presentation/views/home/bloc/home_event.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_bloc.dart';
import 'package:word_mate/presentation/views/topics/bloc/topics_event.dart';
import 'package:word_mate/presentation/widgets/settings/settings_card.dart';

class BackupSection extends StatefulWidget {
  const BackupSection({super.key});

  @override
  State<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends State<BackupSection> {
  final _files = injector<CsvFileService>();
  final _backup = injector<BackupRepository>();
  bool _isBusy = false;
  List<AutoBackup> _autoBackups = const [];
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _loadAutoBackups);
    _loadAutoBackups();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _loadAutoBackups() async {
    try {
      await _backup.autoBackup();
      final backups = await _backup.autoBackups();
      if (mounted) setState(() => _autoBackups = backups);
    } catch (e) {
      debugPrint('Backup list error: $e');
    }
  }

  static String _time(AppLocalizations l10n, DateTime time) =>
      DateFormat.yMd(l10n.localeName).add_Hm().format(time);

  /// [action] trả về thông báo cần hiện, hoặc null nếu người dùng huỷ.
  Future<void> _run(Future<String?> Function() action, String failure) async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    String? message;
    try {
      message = await action();
    } catch (e) {
      debugPrint('Backup error: $e');
      message = failure;
    }
    if (!mounted) return;
    setState(() => _isBusy = false);
    if (message == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ));
  }

  Future<String?> _export(AppLocalizations l10n) async {
    final cards = await _backup.exportCards();
    if (cards.isEmpty) return l10n.exportEmpty;
    final date = DateFormat('yyyy-MM-dd', 'en').format(DateTime.now());
    final saved = await _files.save('word_mate_$date.csv', VocabularyCsv.encode(cards));
    return saved ? l10n.exportDone(cards.length) : null;
  }

  Future<String?> _import(AppLocalizations l10n) async {
    final bytes = await _files.pick();
    if (bytes == null) return null;
    final file = VocabularyCsv.decode(bytes);
    if (file.cards.isEmpty) return l10n.importNothing;
    return _add(l10n, file.cards, invalid: file.invalid);
  }

  Future<String?> _restore(AppLocalizations l10n) async {
    await _loadAutoBackups();
    if (!mounted || _autoBackups.isEmpty) return null;
    final backup = await _chooseBackup(l10n);
    if (backup == null) return null;
    return _add(l10n, await _backup.readAutoBackup(backup));
  }

  Future<AutoBackup?> _chooseBackup(AppLocalizations l10n) => showDialog<AutoBackup>(
        context: context,
        builder: (context) => SimpleDialog(
          backgroundColor: context.palette.sheet,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
          title: Text(
            l10n.autoBackup,
            style: TextStyle(color: context.palette.ink, fontSize: 18.sp, fontWeight: FontWeight.bold),
          ),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 0, 24.w, 8.h),
              child: Text(
                l10n.autoBackupNote,
                style: TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 13.sp, height: 1.4),
              ),
            ),
            for (final backup in _autoBackups)
              ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 24.w),
                title: Text(
                  _time(l10n, backup.time),
                  style: TextStyle(color: context.palette.ink, fontSize: 15.sp, fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  l10n.autoBackupWords(backup.words),
                  style: TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 13.sp),
                ),
                onTap: () => Navigator.pop(context, backup),
              ),
          ],
        ),
      );

  /// Hỏi lại rồi thêm các từ còn thiếu.
  Future<String?> _add(AppLocalizations l10n, List<BackupCard> cards, {int invalid = 0}) async {
    if (!mounted) return null;
    final homeBloc = context.read<HomeBloc>();
    final topicsBloc = context.read<TopicsBloc>();
    if (!await _confirm(l10n, cards)) return null;

    final result = await _backup.importCards(cards, invalid: invalid);
    if (!homeBloc.isClosed) homeBloc.add(LoadHomeDataEvent());
    if (!topicsBloc.isClosed) topicsBloc.add(LoadTopicsEvent());
    return [
      l10n.importDone(result.added),
      if (result.duplicates > 0) l10n.importSkipped(result.duplicates),
      if (result.invalid > 0) l10n.importInvalid(result.invalid),
    ].join(' ');
  }

  /// Cho xem trước vài từ để người dùng biết đã chọn đúng file.
  Future<bool> _confirm(AppLocalizations l10n, List<BackupCard> cards) async {
    final preview = cards.take(3).map((c) => '• ${c.word}: ${c.meaning}').join('\n');
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.palette.sheet,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
        title: Text(
          l10n.importConfirmTitle(cards.length),
          style: TextStyle(color: context.palette.ink, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              preview,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.palette.ink, fontSize: 14.sp, height: 1.5),
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.importConfirmMessage,
              style: TextStyle(color: context.palette.ink.withValues(alpha: 0.7), fontSize: 13.sp),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel, style: TextStyle(color: context.palette.ink.withValues(alpha: 0xB3 / 255))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              l10n.importAction,
              style: TextStyle(color: context.palette.accentIcon, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SettingsCard(
      children: [
        SettingsRow(
          icon: Icons.save_alt_rounded,
          title: l10n.exportWords,
          subtitle: l10n.exportWordsHint,
          onTap: _isBusy ? null : () => _run(() => _export(l10n), l10n.exportFailed),
        ),
        SettingsRow(
          icon: Icons.upload_file_rounded,
          title: l10n.importWords,
          subtitle: l10n.importWordsHint,
          onTap: _isBusy ? null : () => _run(() => _import(l10n), l10n.importFailed),
        ),
        SettingsRow(
          icon: Icons.history_rounded,
          title: l10n.autoBackup,
          subtitle: _autoBackups.isEmpty
              ? l10n.autoBackupHint
              : l10n.autoBackupLast(_time(l10n, _autoBackups.first.time)),
          onTap: _isBusy || _autoBackups.isEmpty
              ? null
              : () => _run(() => _restore(l10n), l10n.autoBackupFailed),
        ),
        if (_isBusy) const LinearProgressIndicator(minHeight: 2),
      ],
    );
  }
}
