import 'package:flutter/material.dart';
import 'package:word_mate/presentation/theme/app_style.dart';

/// Bảng màu của một giao diện. Màn hình lấy màu từ đây (`context.palette`),
/// không viết màu thẳng, để đổi giao diện là đổi được toàn app.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final AppStyle style;
  final Brightness brightness;
  final List<Color> background;

  /// Chữ và biểu tượng trên nền, trên thẻ.
  final Color ink;

  /// Chữ và biểu tượng trên nền màu nhấn.
  final Color onAccent;
  final Color accent;
  final Color accentDeep;
  final Color accentStrong;
  final Color accentAlt;
  final Color accentSoft;
  final Color accentIcon;
  final Color accentLink;
  final List<Color> fab;
  final List<Color> dialogButton;

  final Color sheet;
  final Color tile;
  final Color flashCard;

  final Color positive;
  final Color success;
  final List<Color> goal;
  final Color warning;
  final Color danger;
  final Color dangerText;
  final Color badge;
  final Color badgeText;

  final Color navIcon;
  final Color navLabel;
  final Color navMark;

  final Color _card;
  final bool _solidCard;

  const AppPalette({
    required this.style,
    required this.brightness,
    required this.background,
    required this.ink,
    required this.onAccent,
    required this.accent,
    required this.accentDeep,
    required this.accentStrong,
    required this.accentAlt,
    required this.accentSoft,
    required this.accentIcon,
    required this.accentLink,
    required this.fab,
    required this.dialogButton,
    required this.sheet,
    required this.tile,
    required this.flashCard,
    required this.positive,
    required this.success,
    required this.goal,
    required this.warning,
    required this.danger,
    required this.dangerText,
    required this.badge,
    required this.badgeText,
    required this.navIcon,
    required this.navLabel,
    required this.navMark,
    required Color card,
    required bool solidCard,
  })  : _card = card,
        _solidCard = solidCard;

  /// Giao diện có cảnh: suy ra các màu phụ từ vài màu chính.
  const AppPalette._scene({
    required this.style,
    required this.brightness,
    required this.background,
    required this.ink,
    required this.accent,
    required this.accentDeep,
    required Color card,
    required this.sheet,
    required this.positive,
    required this.warning,
    required this.danger,
    required this.navMark,
    Color? accentText,
  })  : onAccent = Colors.white,
        accentStrong = accentDeep,
        accentAlt = accentText ?? accent,
        accentSoft = accentText ?? accent,
        accentIcon = accentText ?? accent,
        accentLink = accentText ?? accent,
        fab = const [],
        dialogButton = const [],
        tile = card,
        flashCard = card,
        success = positive,
        goal = const [],
        dangerText = danger,
        badge = danger,
        badgeText = danger,
        navIcon = ink,
        navLabel = ink,
        _card = card,
        _solidCard = true;

  bool get isDark => brightness == Brightness.dark;

  /// Nền của thẻ lớn. [alpha] là độ trong của thẻ kính ở giao diện gốc.
  Color card(double alpha) => _solidCard ? _card : _card.withValues(alpha: alpha);

  /// Nền của ô nhỏ nằm trong thẻ: chip, ô nhập, nút phụ.
  Color fill(double alpha) => ink.withValues(alpha: _solidCard && !isDark ? alpha * 0.7 : alpha);

  /// Thanh điều hướng nổi trên nội dung nên cần gần như đặc để luôn đọc được chữ.
  Color get navBar => _solidCard ? _card.withValues(alpha: 0.98) : _card.withValues(alpha: 0.05);

  Color get deleteAction => style == AppStyle.classic ? Colors.redAccent : danger;

  /// Viền.
  Color line(double alpha) => ink.withValues(alpha: alpha);

  List<Color> get fabColors => fab.isEmpty ? [accent, accentDeep] : fab;
  List<Color> get dialogButtonColors => dialogButton.isEmpty ? [accent, accentDeep] : dialogButton;
  List<Color> get goalColors => goal.isEmpty ? [accent, accent] : goal;

  /// Màu nhấn dùng cho chữ và biểu tượng nằm trên thẻ.
  Color get accentInk => style == AppStyle.classic ? accentLink : accentSoft;

  Color get successSurface =>
      style == AppStyle.classic ? const Color(0xFF1B3B3B) : success.withValues(alpha: 0.14);

  Color get searchButton => style == AppStyle.classic ? const Color(0xFF1A1235) : accentDeep;

  static const classic = AppPalette(
    style: AppStyle.classic,
    brightness: Brightness.dark,
    background: [Color(0xFF2C1B4D), Color(0xFF1B2B4D), Color(0xFF0F4A5E)],
    ink: Colors.white,
    onAccent: Colors.white,
    accent: Color(0xFF9D63FF),
    accentDeep: Color(0xFF6F3AE0),
    accentStrong: Color(0xFF7C45E6),
    accentAlt: Color(0xFF9E5DF2),
    accentSoft: Color(0xFFC49BFF),
    accentIcon: Color(0xFFB794FF),
    accentLink: Color(0xFFC9AEFF),
    fab: [Color(0xFF5E5CE6), Color(0xFF3B39C2)],
    dialogButton: [Color(0xFF8C71F2), Color(0xFF6C5DD3)],
    sheet: Color(0xFF281E4E),
    tile: Color.from(alpha: 0.3, red: 0x1E / 255, green: 0x16 / 255, blue: 0x3B / 255),
    flashCard: Color(0xFF1E163B),
    positive: Color(0xFF2FE3D6),
    success: Color(0xFF4ADE80),
    goal: [Color(0xFF6FE08D), Color(0xFF3DDC84)],
    warning: Color(0xFFFFAB40),
    danger: Color(0xFFF87171),
    dangerText: Color(0xFFFFB6B6),
    badge: Color(0xFFFF6B6B),
    badgeText: Color(0xFFFFB6B6),
    navIcon: Color(0xFF9E9E9E),
    navLabel: Color(0xFFBDBDBD),
    navMark: Color(0xFFFF9800),
    card: Colors.white,
    solidCard: false,
  );

  static const terrace = AppPalette._scene(
    style: AppStyle.terrace,
    brightness: Brightness.light,
    background: [Color(0xFFE6EDD3), Color(0xFFDDE7C8)],
    ink: Color(0xFF191A0F),
    accent: Color(0xFF3D6843),
    accentDeep: Color(0xFF335A3A),
    card: Color(0xFFFAF8E9),
    sheet: Color(0xFFF5F4E2),
    positive: Color(0xFF1A6257),
    warning: Color(0xFF7F4900),
    danger: Color(0xFFA02D23),
    navMark: Color(0xFFD98A2B),
  );

  static const bay = AppPalette._scene(
    style: AppStyle.bay,
    brightness: Brightness.light,
    background: [Color(0xFFDDF0F1), Color(0xFFCCE6EA)],
    ink: Color(0xFF0B2128),
    accent: Color(0xFF17637A),
    accentDeep: Color(0xFF124F63),
    card: Color(0xFFF5FBFB),
    sheet: Color(0xFFECF7F8),
    positive: Color(0xFF17593F),
    warning: Color(0xFF7D4600),
    danger: Color(0xFFA31F18),
    navMark: Color(0xFFE0762E),
  );

  static const oldTown = AppPalette._scene(
    style: AppStyle.oldTown,
    brightness: Brightness.light,
    background: [Color(0xFFF0E1C9), Color(0xFFEBD8C0)],
    ink: Color(0xFF20150C),
    accent: Color(0xFF7D4D2D),
    accentDeep: Color(0xFF61391F),
    card: Color(0xFFFBF3E3),
    sheet: Color(0xFFFAF0E0),
    positive: Color(0xFF345C30),
    warning: Color(0xFF7D4600),
    danger: Color(0xFF962A19),
    navMark: Color(0xFFD99A2B),
  );

  static const riverNight = AppPalette._scene(
    style: AppStyle.riverNight,
    brightness: Brightness.dark,
    background: [Color(0xFF0B0B17), Color(0xFF17143A)],
    ink: Color(0xFFF5F4FF),
    accent: Color(0xFF7068E8),
    accentDeep: Color(0xFF5248C4),
    accentText: Color(0xFFB0ABFF),
    card: Color(0xFF1C1B36),
    sheet: Color(0xFF201E40),
    positive: Color(0xFF7FE0D0),
    warning: Color(0xFFFFC46B),
    danger: Color(0xFFFF9A9A),
    navMark: Color(0xFFF3CE8A),
  );

  static AppPalette of(AppStyle style) => switch (style) {
        AppStyle.classic => classic,
        AppStyle.terrace => terrace,
        AppStyle.bay => bay,
        AppStyle.oldTown => oldTown,
        AppStyle.riverNight => riverNight,
      };

  /// Font duy nhất của app, có đủ tiếng Việt và ký hiệu phiên âm.
  static const fontFamily = 'Inter';

  /// Inter đã giãn chữ sẵn, bỏ phần giãn thêm vốn dành cho Roboto.
  static final _typography = Typography.material2021(
    englishLike: Typography.englishLike2021.apply(letterSpacingFactor: 0),
  );

  ThemeData get themeData {
    if (style == AppStyle.classic) {
      return ThemeData(fontFamily: fontFamily, typography: _typography, extensions: [this]);
    }
    final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness);
    return ThemeData(
      fontFamily: fontFamily,
      typography: _typography,
      colorScheme: scheme,
      extensions: [this],
      textSelectionTheme: TextSelectionThemeData(cursorColor: accentSoft, selectionHandleColor: accentSoft),
    );
  }

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.classic;
}
