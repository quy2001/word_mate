import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/widgets/add_word/word_pickers.dart';

/// Nghĩa tiếng Việt gợi ý cho từ đang nhập. Chạm để điền vào ô nghĩa, chạm thêm
/// nghĩa khác để ghép, chạm lại để bỏ.
class MeaningSuggestions extends StatefulWidget {
  final TextEditingController word;
  final TextEditingController meaning;

  /// Đã chọn loại từ thì chỉ gợi ý nghĩa của loại đó.
  final String? type;

  /// Nội dung mới của ô nghĩa. [type] là loại từ của nghĩa vừa thêm, null khi bỏ bớt.
  final void Function(String meaning, String? type) onChanged;

  const MeaningSuggestions({
    super.key,
    required this.word,
    required this.meaning,
    required this.type,
    required this.onChanged,
  });

  @override
  State<MeaningSuggestions> createState() => _MeaningSuggestionsState();
}

class _MeaningSuggestionsState extends State<MeaningSuggestions> {
  static const _delay = Duration(milliseconds: 200);

  final _repository = injector<DictionaryRepository>();
  List<MeaningSuggestion> _items = const [];
  String _word = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    widget.word.addListener(_onWordChanged);
    _onWordChanged();
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.word.removeListener(_onWordChanged);
    super.dispose();
  }

  void _onWordChanged() {
    final word = widget.word.text.trim();
    if (word == _word) return; // di chuyển con trỏ cũng gọi vào đây
    _word = word;
    _timer?.cancel();
    if (word.length < 2) {
      if (_items.isNotEmpty) setState(() => _items = const []);
      return;
    }
    _timer = Timer(_delay, () async {
      final items = await _suggest(word);
      if (mounted && word == _word) setState(() => _items = items);
    });
  }

  /// Không đọc được từ điển thì chỉ là không có gợi ý.
  Future<List<MeaningSuggestion>> _suggest(String word) async {
    try {
      return await _repository.suggestMeanings(word);
    } catch (e) {
      debugPrint('Meaning lookup error: $e');
      return const [];
    }
  }

  static List<String> _split(String text) =>
      [for (final part in text.split(';')) if (part.trim().isNotEmpty) part.trim()];

  void _toggle(MeaningSuggestion item) {
    final parts = _split(widget.meaning.text);
    final isAdding = !parts.remove(item.text);
    if (isAdding) parts.add(item.text);
    final text = parts.join('; ');
    widget.meaning.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    widget.onChanged(text, isAdding ? item.type : null);
  }

  @override
  Widget build(BuildContext context) {
    final sameType = [for (final item in _items) if (item.type == widget.type) item];
    final items = sameType.isEmpty ? _items : sameType;
    return AnimatedSize(
      duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topLeft,
      child: items.isEmpty
          ? const SizedBox(width: double.infinity)
          : ValueListenableBuilder(
              valueListenable: widget.meaning,
              builder: (context, value, _) {
                final chosen = _split(value.text);
                return SingleChildScrollView(
                  // Từ khác thì quay về nghĩa đầu tiên
                  key: ValueKey(items.first),
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.only(top: 4.h),
                  child: Row(
                    children: [
                      Tooltip(
                        message: AppLocalizations.of(context)!.meaningSuggestions,
                        child: Icon(Icons.lightbulb_rounded, color: context.palette.warning, size: 18.r),
                      ),
                      for (final item in items)
                        Padding(
                          padding: EdgeInsets.only(left: 6.w),
                          child: _chip(context, item, isChosen: chosen.contains(item.text)),
                        ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _chip(BuildContext context, MeaningSuggestion item, {required bool isChosen}) {
    final palette = context.palette;
    final color = WordTypePicker.colorOf(item.type);
    return Semantics(
      button: true,
      selected: isChosen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _toggle(item),
        // Vùng chạm cao hơn phần nhìn thấy
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 36),
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 6),
            decoration: BoxDecoration(
              color: isChosen ? color.withValues(alpha: 0.32) : palette.sheet.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: isChosen ? color : palette.line(0.16)),
            ),
            child: Row(
              children: [
                isChosen
                    ? Icon(Icons.check_rounded, color: palette.ink, size: 15.r)
                    : Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                      ),
                SizedBox(width: 6.w),
                Text(
                  item.text,
                  style: TextStyle(color: palette.ink, fontSize: 13.5.sp, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
