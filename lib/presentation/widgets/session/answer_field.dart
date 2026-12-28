import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/utils.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

/// Ô viết tiếng Anh. Tắt tự sửa và gợi ý của bàn phím để không lộ đáp án.
class AnswerField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool enabled;
  final bool autofocus;
  final bool isSentence;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  const AnswerField({
    super.key,
    required this.controller,
    required this.hint,
    this.enabled = true,
    this.autofocus = false,
    this.isSentence = false,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18.r),
          borderSide: BorderSide(color: color, width: width),
        );
    final style = TextStyle(
      color: palette.ink,
      fontSize: isSentence ? 17.sp : 22.sp,
      fontWeight: isSentence ? FontWeight.w500 : FontWeight.w700,
    );
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      // Chừa chỗ để thấy cả các dòng nhắc bên dưới khi bàn phím đang mở
      scrollPadding: EdgeInsets.fromLTRB(20, 20, 20, isSentence ? 130.h : 50.h),
      autocorrect: false,
      enableSuggestions: false,
      minLines: isSentence ? 2 : 1,
      maxLines: isSentence ? 4 : 1,
      maxLength: isSentence ? 200 : 60,
      textCapitalization: isSentence ? TextCapitalization.sentences : TextCapitalization.none,
      textInputAction: TextInputAction.done,
      keyboardType: TextInputType.text,
      inputFormatters: const [EnglishWordInputFormatter()],
      onChanged: onChanged,
      // Trả lời gần đúng thì còn sửa tiếp, nên không tự đóng bàn phím ở đây
      onEditingComplete: onSubmitted ?? () => FocusScope.of(context).unfocus(),
      cursorColor: palette.accentInk,
      style: style,
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: style.copyWith(color: palette.ink.withValues(alpha: 0.55), fontWeight: FontWeight.w500),
        filled: true,
        fillColor: palette.fill(0.06),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        enabledBorder: border(palette.line(0.2), 1),
        disabledBorder: border(palette.line(0.12), 1),
        focusedBorder: border(palette.accentInk, 1.6),
      ),
    );
  }
}
