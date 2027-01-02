import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/domain/entities/word_pack.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/responsive/screen_fit.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/word_packs/word_packs_cubit.dart';
import 'package:word_mate/presentation/widgets/circle_icon_button.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';
import 'package:word_mate/presentation/widgets/load_error_view.dart';
import 'package:word_mate/presentation/widgets/register/gradient_background.dart';
import 'package:word_mate/presentation/widgets/word_packs/word_pack_tile.dart';

/// Các bộ từ có sẵn, hoặc thẳng vào một bộ khi có [only]. Đóng lại với true nếu
/// đã thêm từ.
class WordPacksScreen extends StatelessWidget {
  final WordPackId? only;

  const WordPacksScreen({super.key, this.only});

  static Route<bool> route({WordPackId? only}) =>
      MaterialPageRoute(builder: (_) => WordPacksScreen(only: only));

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => injector<WordPacksCubit>()..load(),
        child: BlocBuilder<WordPacksCubit, WordPacksState>(
          buildWhen: (a, b) => a.status != b.status,
          builder: (context, state) => switch (state.status) {
            WordPacksStatus.loading => _Page(
                title: AppLocalizations.of(context)!.wordPacks,
                child: Center(child: CircularProgressIndicator(color: context.palette.accentInk)),
              ),
            WordPacksStatus.error => _Page(
                title: AppLocalizations.of(context)!.wordPacks,
                child: LoadErrorView(
                  message: AppLocalizations.of(context)!.failedToLoadData,
                  onRetry: context.read<WordPacksCubit>().load,
                ),
              ),
            WordPacksStatus.ready => only == null
                ? _PackList(state: state)
                : _PackDetail(pack: state.packs.firstWhere((p) => p.id == only), saved: state.saved),
          },
        ),
      );
}

class _Page extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? footer;

  const _Page({required this.title, required this.child, this.footer});

  @override
  Widget build(BuildContext context) {
    final side = context.sidePadding(20.w, ContentWidth.page);
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: side, vertical: 10.h),
                child: Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: AppLocalizations.of(context)!.goBack,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: context.palette.ink, fontSize: 22.sp, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: child),
              if (footer != null) Padding(padding: EdgeInsets.fromLTRB(side, 10.h, side, 12.h), child: footer),
            ],
          ),
        ),
      ),
    );
  }
}

class _PackList extends StatelessWidget {
  final WordPacksState state;

  const _PackList({required this.state});

  Future<void> _open(BuildContext context, WordPack pack) async {
    final navigator = Navigator.of(context);
    final cubit = context.read<WordPacksCubit>();
    final added = await navigator.push<bool>(MaterialPageRoute(
      builder: (_) => BlocProvider.value(value: cubit, child: _PackDetail(pack: pack, saved: state.saved)),
    ));
    if (added == true && context.mounted) navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final side = context.sidePadding(20.w, ContentWidth.page);
    return _Page(
      title: l10n.wordPacks,
      child: ListView(
        padding: EdgeInsets.fromLTRB(side, 6.h, side, 20.h),
        children: [
          Text(
            l10n.packNote,
            style: TextStyle(color: context.palette.ink.withValues(alpha: 0.75), fontSize: 14.sp, height: 1.4),
          ),
          SizedBox(height: 16.h),
          for (final (i, pack) in state.packs.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: Entrance(
                index: i,
                child: WordPackTile(
                  icon: pack.id.icon,
                  title: AppUtils.getLocalizedTopicName(topicId: null, rawName: pack.id.topicName, l10n: l10n),
                  note: l10n.packProgress(state.savedIn(pack), pack.words.length),
                  isDone: state.savedIn(pack) == pack.words.length,
                  onTap: () => _open(context, pack),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Xem trước từng từ, bỏ chọn từ đã biết rồi thêm một lần.
class _PackDetail extends StatefulWidget {
  final WordPack pack;
  final Set<String> saved;

  const _PackDetail({required this.pack, required this.saved});

  @override
  State<_PackDetail> createState() => _PackDetailState();
}

class _PackDetailState extends State<_PackDetail> {
  late final _available = [for (final w in widget.pack.words) if (!widget.saved.contains(w.key)) w];
  late final _selected = {..._available};

  void _toggle(PackWord word) =>
      setState(() => _selected.contains(word) ? _selected.remove(word) : _selected.add(word));

  Future<void> _add(String topic) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final count = await context.read<WordPacksCubit>().add(widget.pack, _available.where(_selected.contains).toList());
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(count == null ? l10n.failedToSaveWord : l10n.packAdded(count, topic))),
    );
    if (count != null) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final side = context.sidePadding(20.w, ContentWidth.page);
    final topic = AppUtils.getLocalizedTopicName(topicId: null, rawName: widget.pack.id.topicName, l10n: l10n);
    final isAll = _selected.length == _available.length;
    final isAdding = context.select((WordPacksCubit c) => c.state.isAdding);
    return _Page(
      title: topic,
      footer: HomePrimaryButton(
        label: _available.isEmpty ? l10n.packComplete : l10n.addPackWords(_selected.length),
        icon: _available.isEmpty ? Icons.check_rounded : Icons.add_rounded,
        onPressed: _selected.isEmpty || isAdding ? null : () => _add(topic),
      ),
      child: Column(
        children: [
          if (_available.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: side),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.selectedWords(_selected.length),
                      style: TextStyle(color: palette.ink.withValues(alpha: 0.75), fontSize: 14.sp),
                    ),
                  ),
                  Flexible(
                    fit: FlexFit.tight,
                    child: TextButton(
                      onPressed: () => setState(() => isAll ? _selected.clear() : _selected.addAll(_available)),
                      style: TextButton.styleFrom(foregroundColor: palette.accentInk, minimumSize: const Size(48, 48), alignment: Alignment.centerRight, padding: EdgeInsets.zero),
                      child: Text(
                        isAll ? l10n.deselectAll : l10n.selectAll,
                        textAlign: TextAlign.end,
                        style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(side, 4.h, side, 12.h),
              itemCount: widget.pack.words.length,
              separatorBuilder: (_, __) => SizedBox(height: 10.h),
              itemBuilder: (_, i) {
                final word = widget.pack.words[i];
                return PackWordTile(
                  word: word,
                  isSaved: widget.saved.contains(word.key),
                  isSelected: _selected.contains(word),
                  onToggle: () => _toggle(word),
                  onListen: () => AudioHelper().playWord(context, word: word.word),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
