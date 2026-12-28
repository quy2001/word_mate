import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Giờ, pin, sóng trên thanh trạng thái phải tương phản với nền
    final overlay = palette.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlay.copyWith(statusBarColor: Colors.transparent),
      child: SizedBox.expand(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: palette.background,
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: child,
      ),
      ),
    );
  }
}
