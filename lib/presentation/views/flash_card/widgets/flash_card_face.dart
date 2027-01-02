import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';

/// Tranh trên các thẻ của một phiên học: mỗi từ nhớ được thì nở thêm một vật thể.
class CardScene {
  final int learned;
  final int before;
  final int goal;
  final SceneCache cache;

  const CardScene({required this.learned, required this.before, required this.goal, required this.cache});
}

/// Tấm bưu thiếp: nền giấy của giao diện đang dùng, tranh [art] ở trên, chữ ở dưới.
class FlashCardFrame extends StatelessWidget {
  final Widget art;
  final Widget? body;

  const FlashCardFrame({super.key, required this.art, this.body});

  static BorderRadius get radius => BorderRadius.circular(28.r);

  /// Thẻ thấp hoặc chữ máy quá to thì nhường chỗ cho chữ.
  static double _artHeight(BuildContext context, double height) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    if (height < 420) return 0;
    return height * 0.43 / max(1, scale * 0.85);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final inset = 9.r;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.flashCard,
        borderRadius: radius,
        border: Border.all(color: palette.line(palette.isDark ? 0.16 : 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: palette.isDark ? 0.34 : 0.14),
            blurRadius: 22,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final height = _artHeight(context, box.maxHeight);
          return Column(
            children: [
              if (height > 0)
                Padding(
                  padding: EdgeInsets.fromLTRB(inset, inset, inset, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28.r - inset),
                    child: SizedBox(height: height, width: double.infinity, child: art),
                  ),
                ),
              Expanded(child: body ?? const SizedBox.expand()),
            ],
          );
        },
      ),
    );
  }
}

/// Thẻ nằm dưới trong xấp, chưa lộ từ.
class FlashCardBack extends StatelessWidget {
  final CardScene scene;

  const FlashCardBack({super.key, required this.scene});

  @override
  Widget build(BuildContext context) {
    final style = context.palette.style;
    return ExcludeSemantics(
      child: FlashCardFrame(
        art: SceneStill(
          style: style,
          art: SceneArt.onCard(style),
          learned: scene.learned,
          goal: scene.goal,
          cache: scene.cache,
        ),
      ),
    );
  }
}
