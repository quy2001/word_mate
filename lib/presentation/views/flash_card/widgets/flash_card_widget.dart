import 'dart:math';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/common/index.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/services/card_sentences.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/motion/entrance.dart';
import 'package:word_mate/presentation/motion/letter_rise.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';
import 'package:word_mate/presentation/theme/scenes/scene_art.dart';
import 'package:word_mate/presentation/widgets/listen_buttons.dart';
import 'package:word_mate/presentation/widgets/session/highlighted_sentence.dart';

import 'flash_card_face.dart';

/// Thẻ từ hai mặt, lấp đầy khung chứa, như một tấm bưu thiếp của giao diện đang
/// dùng. Thẻ nghiêng theo tay, tranh có chiều sâu và chữ trồi lên khi được lật tới.
class FlashCardWidget extends StatefulWidget {
  final Map<String, dynamic> cardData;
  final CardScene scene;
  final bool isFlipped;
  final VoidCallback? onFlip;

  /// Quãng đang kéo thẻ, tính theo ngưỡng: 1 là đã đủ xa để tính "đã nhớ", -1 là
  /// "chưa nhớ".
  final ValueListenable<Offset>? pull;

  const FlashCardWidget({
    super.key,
    required this.cardData,
    required this.scene,
    this.isFlipped = false,
    this.onFlip,
    this.pull,
  });

  @override
  State<FlashCardWidget> createState() => _FlashCardWidgetState();
}

class _FlashCardWidgetState extends State<FlashCardWidget> with TickerProviderStateMixin {
  late final AnimationController _flip;
  late final Animation<double> _turn = CurvedAnimation(
    parent: _flip,
    curve: const Cubic(0.3, 0, 0.15, 1),
    reverseCurve: const Cubic(0.85, 0, 0.7, 1),
  );

  /// Thẻ vừa lên đầu xấp thì đu đưa rồi tắt dần.
  late final _arrive = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  /// Độ nghiêng của cả thẻ: theo tay kéo, cộng phần đu đưa lúc mới lên.
  final _tilt = ValueNotifier(Offset.zero);

  CardSentences _sentences = const CardSentences();
  bool _isHintShown = false;

  @override
  void initState() {
    super.initState();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: widget.isFlipped ? 1 : 0,
    );
    _arrive.addListener(_updateTilt);
    widget.pull?.addListener(_updateTilt);
    _sentences = _pick(const []);
    _loadSentences();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arrive.isDismissed && !context.reduceMotion) _arrive.forward();
  }

  @override
  void didUpdateWidget(FlashCardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pull != oldWidget.pull) {
      oldWidget.pull?.removeListener(_updateTilt);
      widget.pull?.addListener(_updateTilt);
    }
    if (widget.cardData['card_id'] != oldWidget.cardData['card_id']) {
      _isHintShown = false;
      _sentences = _pick(const []);
      _loadSentences();
    }
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (context.reduceMotion) {
        _flip.value = widget.isFlipped ? 1 : 0;
      } else {
        widget.isFlipped ? _flip.forward() : _flip.reverse();
      }
    }
  }

  @override
  void dispose() {
    widget.pull?.removeListener(_updateTilt);
    _arrive.dispose();
    _flip.dispose();
    _tilt.dispose();
    super.dispose();
  }

  Offset get _pull => widget.pull?.value ?? Offset.zero;

  void _updateTilt() {
    final t = _arrive.value;
    final swing = _arrive.isAnimating ? pow(1 - t, 2).toDouble() : 0.0;
    _tilt.value = Offset(
      (_pull.dx * 0.5).clamp(-0.7, 0.7) + 0.5 * swing * sin(t * 13),
      (_pull.dy * 0.4).clamp(-0.5, 0.5) + 0.28 * swing * sin(t * 10),
    );
  }

  /// Câu trả lời đang hướng tới: dương là đã nhớ, âm là chưa nhớ, trị tuyệt đối
  /// là độ rõ 0-1.
  double get _answer => _pull.dx.sign * ((_pull.dx.abs() - 0.12) / 0.88).clamp(0.0, 1.0);

  String _field(String key) => widget.cardData[key] as String? ?? '';

  CardSentences _pick(List<ExampleSentence> dictionary) => CardSentences.pick(
        word: _field('word'),
        meaning: _field('meaning'),
        example: _field('example'),
        dictionary: dictionary,
      );

  Future<void> _loadSentences() async {
    final id = widget.cardData['card_id'];
    try {
      final found = await injector<DictionaryRepository>().examples(_field('word'), meaning: _field('meaning'));
      if (mounted && id == widget.cardData['card_id']) setState(() => _sentences = _pick(found));
    } catch (e) {
      // Không đọc được từ điển thì thẻ vẫn dùng được, chỉ thiếu câu mẫu
      debugPrint('Flash card sentences error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = context.palette.style;
    final front = _buildBody(const ValueKey('front'), _buildFront(l10n), l10n.flipHint);
    final back = _buildBody(const ValueKey('back'), _buildBack(l10n), l10n.swipeHint);
    final art = SceneView(
      style: style,
      art: SceneArt.onCard(style),
      learned: widget.scene.learned,
      initialLearned: widget.scene.before,
      goal: widget.scene.goal,
      cache: widget.scene.cache,
      tilt: _tilt,
      isTouchable: false,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onFlip == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              widget.onFlip!();
            },
      child: AnimatedBuilder(
        animation: Listenable.merge([_turn, _tilt]),
        builder: (context, _) {
          final turn = _turn.value;
          final isFront = turn < 0.5;
          // Thẻ nhấc khỏi mặt bàn khi đang lật
          final lift = sin(pi * turn);
          // Mặt sau được xoay thêm nửa vòng để chữ không bị ngược
          final angle = (turn - (isFront ? 0 : 1)) * pi;
          final tilt = _tilt.value;
          final scale = 1 - 0.08 * lift;
          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..translateByDouble(0, -16 * lift, 0, 1)
              ..rotateY(angle + tilt.dx * 0.3)
              ..rotateX(-tilt.dy * 0.26)
              ..rotateZ(0.04 * lift)
              ..scaleByDouble(scale, scale, 1, 1),
            alignment: Alignment.center,
            child: Stack(
              fit: StackFit.expand,
              children: [
                FlashCardFrame(art: art, body: isFront ? front : back),
                if (_answer != 0) _AnswerMark(strength: _answer, l10n: l10n),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(Key key, List<Widget> children, String note) => RepaintBoundary(
        key: key,
        child: Padding(
          padding: EdgeInsets.fromLTRB(22.w, 16.h, 22.w, 14.h),
          child: Column(
            children: [
              _CardHeader(
                label: AppUtils.getLocalizedWordType(_field('type'), AppLocalizations.of(context)!),
                streak: widget.cardData['streak'] as int? ?? 0,
              ),
              Expanded(child: _ScrollableMiddle(children: children)),
              SizedBox(height: 6.h),
              Text(
                note,
                style: TextStyle(color: context.palette.ink.withValues(alpha: 0.65), fontSize: 12.sp),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );

  List<Widget> _buildFront(AppLocalizations l10n) {
    final palette = context.palette;
    final word = _field('word');
    final ipa = _field('ipa');
    final longest = word.split(' ').fold(0, (n, part) => max(n, part.length));
    final text = LetterRise(
      word,
      textAlign: TextAlign.start,
      delay: const Duration(milliseconds: 120),
      style: TextStyle(
        color: palette.ink,
        fontSize: longest > 14 ? 32.sp : (longest > 10 ? 40.sp : 48.sp),
        fontWeight: FontWeight.bold,
        letterSpacing: -1.1,
        height: 1.15,
      ),
    );
    return [
      // Một từ thì thu nhỏ cho vừa chứ không ngắt giữa từ
      word.contains(' ') ? text : FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: text),
      if (ipa.isNotEmpty)
        Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Entrance(
            index: 3,
            child: Text(ipa, style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 18.sp)),
          ),
        ),
      SizedBox(height: 18.h),
      Entrance(index: 5, child: _buildActions(l10n)),
    ];
  }

  /// Nghe, và câu tiếng Anh giúp tự nhớ ra nghĩa trước khi phải lật thẻ.
  Widget _buildActions(AppLocalizations l10n) {
    final palette = context.palette;
    final hint = _sentences.hint;
    final isOpen = _isHintShown && hint != null;
    return AnimatedSize(
      duration: context.reduceMotion ? Duration.zero : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ListenButtons(_field('word')),
              if (!isOpen)
                // Giữ sẵn chỗ khi chưa đọc xong câu, để chữ trên thẻ không nhảy
                Visibility(
                  visible: hint != null,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: TextButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _isHintShown = true);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: palette.accentInk,
                      minimumSize: const Size(0, 44),
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      shape: StadiumBorder(side: BorderSide(color: palette.line(0.18))),
                    ),
                    icon: Icon(Icons.lightbulb_outline_rounded, size: 19.sp),
                    label: Text(l10n.cardHint, style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ),
          if (isOpen)
            Padding(
              padding: EdgeInsets.only(top: 16.h),
              child: Entrance(child: _Quote(child: HighlightedSentence(hint, showTranslation: false))),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildBack(AppLocalizations l10n) {
    final palette = context.palette;
    final ipa = _field('ipa');
    final meaning = _field('meaning');
    return [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _field('word'),
                  style: TextStyle(color: palette.accentInk, fontSize: 19.sp, fontWeight: FontWeight.w700),
                ),
                if (ipa.isNotEmpty)
                  Text(ipa, style: TextStyle(color: palette.ink.withValues(alpha: 0.7), fontSize: 14.sp)),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          ListenButtons(_field('word')),
        ],
      ),
      SizedBox(height: 12.h),
      LetterRise(
        meaning,
        textAlign: TextAlign.start,
        style: TextStyle(
          color: palette.ink,
          fontSize: meaning.length > 22 ? 28.sp : 38.sp,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          height: 1.2,
        ),
      ),
      for (final (i, sentence) in _sentences.all.indexed)
        Padding(
          padding: EdgeInsets.only(top: 14.h),
          child: Entrance(index: 3 + i, child: _Quote(child: HighlightedSentence(sentence))),
        ),
    ];
  }
}

/// Viền và con dấu hiện dần khi kéo thẻ. Tự pha độ trong vào từng màu, vì phủ
/// Opacity cả thẻ phải vẽ thêm một lượt toàn màn, máy yếu sẽ giật.
class _AnswerMark extends StatelessWidget {
  final double strength;
  final AppLocalizations l10n;

  const _AnswerMark({required this.strength, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isKnown = strength > 0;
    final shown = strength.abs();
    final color = (isKnown ? palette.positive : palette.warning).withValues(alpha: shown);
    return ExcludeSemantics(
      child: Container(
        // Dấu nằm ở góc còn thấy được khi thẻ trượt đi
        alignment: isKnown ? Alignment.topLeft : Alignment.topRight,
        padding: EdgeInsets.all(26.w),
        decoration: BoxDecoration(
          borderRadius: FlashCardFrame.radius,
          border: Border.all(color: color, width: 3),
        ),
        child: Transform.rotate(
          angle: isKnown ? -0.14 : 0.14,
          child: Transform.scale(
            scale: 1.4 - 0.4 * shown,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: palette.flashCard.withValues(alpha: 0.94 * shown),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: color, width: 2.5),
              ),
              child: Text(
                isKnown ? l10n.remembered : l10n.notRemembered,
                style: TextStyle(color: color, fontSize: 23.sp, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Loại từ bên trái, số lần nhớ đúng liên tiếp bên phải.
class _CardHeader extends StatelessWidget {
  static const _dots = 5;

  final String label;
  final int streak;

  const _CardHeader({required this.label, required this.streak});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: palette.accentInk, fontSize: 14.sp, fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(width: 12.w),
        Tooltip(
          message: AppLocalizations.of(context)!.recallStreak(streak),
          triggerMode: TooltipTriggerMode.tap,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5.w,
              children: [
                for (var i = 0; i < _dots; i++)
                  Container(
                    width: 8.r,
                    height: 8.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < streak ? palette.accentInk : null,
                      border: Border.all(color: i < streak ? palette.accentInk : palette.line(0.4), width: 1.3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Câu mẫu, có vạch màu nhấn bên trái như trích dẫn.
class _Quote extends StatelessWidget {
  final Widget child;

  const _Quote({required this.child});

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.only(left: 14.w),
        decoration: BoxDecoration(border: Border(left: BorderSide(color: context.palette.accentInk, width: 3))),
        child: child,
      );
}

/// Canh giữa theo chiều dọc, chữ sát trái, tự cuộn khi nội dung dài hơn thẻ.
class _ScrollableMiddle extends StatelessWidget {
  final List<Widget> children;

  const _ScrollableMiddle({required this.children});

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.centerLeft,
        child: SingleChildScrollView(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      );
}
