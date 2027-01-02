import 'package:flutter/material.dart';
import 'package:word_mate/gen/assets.gen.dart';
import 'package:word_mate/l10n/app_localizations.dart';

/// Một ảnh đại diện để chọn, có tên và trạng thái cho trình đọc màn hình.
class AvatarOption extends StatelessWidget {
  final String path;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget child;

  const AvatarOption({
    super.key,
    required this.path,
    required this.isSelected,
    required this.onTap,
    required this.child,
  });

  static String nameOf(String path, AppLocalizations l10n) {
    final images = Assets.images;
    return {
          images.fox.path: l10n.avatarFox,
          images.octopus.path: l10n.avatarOctopus,
          images.moon.path: l10n.avatarMoon,
          images.thunder.path: l10n.avatarThunder,
          images.darts.path: l10n.avatarDarts,
          images.books.path: l10n.avatarBooks,
        }[path] ??
        l10n.chooseAvatar;
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: isSelected,
        label: nameOf(path, AppLocalizations.of(context)!),
        onTap: onTap,
        excludeSemantics: true,
        child: GestureDetector(onTap: onTap, child: child),
      );
}
