import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/core/utils/audio_helper.dart';
import 'package:word_mate/domain/entities/example_sentence.dart';
import 'package:word_mate/domain/repositories/dictionary_repository.dart';
import 'package:word_mate/domain/repositories/sentence_repository.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/use_word/use_word_screen.dart';
import 'package:word_mate/presentation/widgets/home/home_primary_button.dart';
import 'package:word_mate/presentation/widgets/session/highlighted_sentence.dart';
import 'package:word_mate/presentation/widgets/session/word_prompt_card.dart';

/// Câu mẫu có bản dịch và các câu người dùng đã đặt với từ này.
class WordUsageSection extends StatefulWidget {
  final int cardId;
  final String word;
  final String meaning;

  const WordUsageSection({super.key, required this.cardId, required this.word, required this.meaning});

  @override
  State<WordUsageSection> createState() => _WordUsageSectionState();
}

class _WordUsageSectionState extends State<WordUsageSection> {
  List<ExampleSentence> _examples = const [];
  List<OwnSentence> _own = const [];

  @override
  void initState() {
    super.initState();
    _loadExamples();
    _loadOwn();
  }

  @override
  void didUpdateWidget(WordUsageSection old) {
    super.didUpdateWidget(old);
    if (old.word != widget.word || old.meaning != widget.meaning) _loadExamples();
  }

  Future<void> _loadExamples() async {
    final (word, meaning) = (widget.word, widget.meaning);
    try {
      final found = await injector<DictionaryRepository>().examples(word, meaning: meaning);
      if (mounted && word == widget.word && meaning == widget.meaning) setState(() => _examples = found);
    } catch (e) {
      debugPrint('Example sentences error: $e');
    }
  }

  Future<void> _loadOwn() async {
    try {
      final own = await injector<SentenceRepository>().ofCard(widget.cardId);
      if (mounted) setState(() => _own = own);
    } catch (e) {
      debugPrint('Own sentences error: $e');
    }
  }

  Future<void> _write() async {
    await Navigator.of(context).push(UseWordScreen.route(cardIds: [widget.cardId]));
    await _loadOwn();
  }

  Future<void> _delete(OwnSentence sentence) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final sentences = injector<SentenceRepository>();
    try {
      await sentences.delete(sentence.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.failedToSaveWord)));
      return;
    }
    await _loadOwn();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.sentenceDeleted),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () async {
            await sentences.add(cardId: widget.cardId, text: sentence.text);
            if (mounted) await _loadOwn();
          },
        ),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final label = TextStyle(color: palette.ink, fontSize: 16.sp, fontWeight: FontWeight.w700);
    final faded = palette.ink.withValues(alpha: 0.7);
    return PromptCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_examples.isNotEmpty) ...[
            Text(l10n.sampleSentences, style: label),
            for (final sentence in _examples)
              Padding(padding: EdgeInsets.only(top: 8.h), child: HighlightedSentence(sentence)),
            SizedBox(height: 18.h),
          ],
          Text(l10n.yourSentences, style: label),
          SizedBox(height: 6.h),
          if (_own.isEmpty) Text(l10n.noOwnSentences, style: TextStyle(color: faded, fontSize: 14.sp)),
          for (final sentence in _own)
            Row(
              children: [
                Expanded(
                  child: Text(sentence.text, style: TextStyle(color: palette.ink, fontSize: 16.sp, height: 1.35)),
                ),
                IconButton(
                  tooltip: l10n.listenSentence,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.volume_up_rounded, color: faded, size: 20.sp),
                  onPressed: () => AudioHelper().playWord(context, word: sentence.text),
                ),
                IconButton(
                  tooltip: l10n.deleteSentence,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.delete_outline_rounded, color: faded, size: 20.sp),
                  onPressed: () => _delete(sentence),
                ),
              ],
            ),
          SizedBox(height: 14.h),
          HomePrimaryButton(label: l10n.practiceSentences, icon: Icons.edit_note_rounded, onPressed: _write),
        ],
      ),
    );
  }
}
