import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/add_word/word_pickers.dart';

String _nameOf(Map<String, dynamic> topic, AppLocalizations l10n) => AppUtils.getLocalizedTopicName(
      topicId: topic['topic_id'] as int,
      rawName: topic['name'] as String,
      l10n: l10n,
    );

String _emoji(String name, AppLocalizations l10n) {
  if (name == l10n.topicCommunication) return '💬';
  if (name == l10n.topicDailyLife) return '🏡';
  if (name == l10n.topicWork) return '💼';
  if (name == l10n.topicTravel) return '✈️';
  if (name == l10n.topicAcademic) return '🎓';
  return name == l10n.otherTopic ? '📦' : '🏷️';
}

/// Ô chọn chủ đề cao cố định, dù có bao nhiêu chủ đề hay chưa đọc xong danh sách.
/// Chạm vào mới mở danh sách. Có [onCreate] thì thêm được chủ đề mới tại đó.
class TopicPicker extends StatelessWidget {
  final List<Map<String, dynamic>> topics;
  final int? selected;
  final ValueChanged<int> onSelected;
  final ValueChanged<String>? onCreate;

  const TopicPicker({
    super.key,
    required this.topics,
    required this.selected,
    required this.onSelected,
    this.onCreate,
  });

  Future<void> _open(BuildContext context) async {
    // Không để bàn phím bật lại che bảng sau khi chọn xong
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: context.palette.sheet,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28.r))),
      builder: (_) => _TopicList(topics: topics, selected: selected, canCreate: onCreate != null),
    );
    if (!context.mounted) return;
    // Chọn lại chủ đề cũ thì giữ nguyên
    if (picked is int && picked != selected) onSelected(picked);
    if (picked is String) onCreate?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final topic = topics.where((t) => t['topic_id'] == selected).firstOrNull;
    final name = topic == null ? null : _nameOf(topic, l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l10n.topics),
        Semantics(
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: topics.isEmpty ? null : () => _open(context),
            child: Pressable(
              scale: 0.98,
              child: Container(
                constraints: const BoxConstraints(minHeight: 52),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8),
                decoration: BoxDecoration(
                  color: palette.fill(0.06),
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: name == null ? palette.line(0.1) : palette.accentInk, width: 1.2),
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Text(name == null ? '🏷️' : _emoji(name, l10n), style: TextStyle(fontSize: 16.sp)),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Text(
                        name ?? l10n.chooseTopic,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: palette.ink.withValues(alpha: name == null ? 0.7 : 1),
                          fontSize: 15.sp,
                          fontWeight: name == null ? FontWeight.w500 : FontWeight.w600,
                        ),
                      ),
                    ),
                    Icon(Icons.expand_more_rounded, color: palette.ink.withValues(alpha: 0.7), size: 22.sp),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Danh sách chủ đề. Đóng lại kèm id chủ đề đã chọn, hoặc tên chủ đề muốn tạo.
class _TopicList extends StatefulWidget {
  final List<Map<String, dynamic>> topics;
  final int? selected;
  final bool canCreate;

  const _TopicList({required this.topics, required this.selected, required this.canCreate});

  @override
  State<_TopicList> createState() => _TopicListState();
}

class _TopicListState extends State<_TopicList> {
  /// Ít chủ đề thì nhìn là thấy, không cần ô tìm.
  static const _minForSearch = 9;

  String _query = '';

  Future<void> _create() async {
    final name = await _askTopicName(context, initial: _query.trim());
    if (name != null && mounted) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final hasSearch = widget.topics.length >= _minForSearch;
    final shown = [
      for (final t in widget.topics)
        if (_query.trim().isEmpty ||
            VietnameseText.matches(_nameOf(t, l10n), _query.trim()) ||
            VietnameseText.matches(t['name'] as String, _query.trim()))
          t,
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
        child: Column(
          // Có ô tìm thì giữ nguyên chiều cao để bảng không co giật khi lọc
          mainAxisSize: hasSearch ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasSearch)
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 8.h),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  textInputAction: TextInputAction.search,
                  style: TextStyle(color: palette.ink, fontSize: 16.sp),
                  decoration: InputDecoration(
                    hintText: l10n.searchTopics,
                    hintStyle: TextStyle(color: palette.ink.withValues(alpha: 0.65), fontSize: 15.sp),
                    prefixIcon: Icon(Icons.search_rounded, color: palette.ink.withValues(alpha: 0.6), size: 20.sp),
                    filled: true,
                    fillColor: palette.fill(0.06),
                    contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24.r), borderSide: BorderSide.none),
                  ),
                ),
              ),
            Flexible(
              child: ListView(
                shrinkWrap: !hasSearch,
                padding: EdgeInsets.only(bottom: 12.h + MediaQuery.paddingOf(context).bottom),
                children: [
                  if (widget.canCreate)
                    _row(
                      leading: Icon(Icons.add_rounded, color: palette.accentLink, size: 20.sp),
                      label: l10n.newTopic,
                      color: palette.accentLink,
                      onTap: _create,
                    ),
                  for (final topic in shown) _topicRow(topic, l10n),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topicRow(Map<String, dynamic> topic, AppLocalizations l10n) {
    final name = _nameOf(topic, l10n);
    final id = topic['topic_id'] as int;
    return _row(
      leading: ExcludeSemantics(child: Text(_emoji(name, l10n), style: TextStyle(fontSize: 17.sp))),
      label: name,
      isSelected: id == widget.selected,
      onTap: () => Navigator.of(context).pop(id),
    );
  }

  Widget _row({
    required Widget leading,
    required String label,
    Color? color,
    bool isSelected = false,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? palette.accent.withValues(alpha: 0.18) : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 50),
            padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 8),
            child: Row(
              children: [
                SizedBox(width: 28.w, child: Center(child: leading)),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color ?? palette.ink,
                      fontSize: 15.sp,
                      fontWeight: isSelected || color != null ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (isSelected) Icon(Icons.check_rounded, color: palette.accentInk, size: 20.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<String?> _askTopicName(BuildContext context, {required String initial}) {
  final l10n = AppLocalizations.of(context)!;
  final palette = context.palette;
  var name = initial;
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    builder: (dialogContext) {
      void submit() {
        if (name.trim().isNotEmpty) Navigator.of(dialogContext).pop(name.trim());
      }

      return AlertDialog(
        scrollable: true,
        backgroundColor: palette.sheet,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
          side: BorderSide(color: palette.line(0.18), width: 1.2),
        ),
        title: Text(l10n.newTopic, style: TextStyle(color: palette.ink, fontSize: 18.sp)),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          onChanged: (v) => name = v,
          onFieldSubmitted: (_) => submit(),
          style: TextStyle(color: palette.ink, fontSize: 16.sp),
          decoration: InputDecoration(
            hintText: l10n.topicNameHint2,
            hintStyle: TextStyle(color: palette.ink.withValues(alpha: 0.65)),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.line(0.2))),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: palette.accent)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel, style: TextStyle(color: palette.ink.withValues(alpha: 0.7))),
          ),
          TextButton(
            onPressed: submit,
            child: Text(l10n.add, style: TextStyle(color: palette.accentInk, fontWeight: FontWeight.w600)),
          ),
        ],
      );
    },
  );
}
