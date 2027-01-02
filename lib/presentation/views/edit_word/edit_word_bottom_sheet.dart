import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_bloc.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_event.dart';
import 'package:word_mate/presentation/views/edit_word/bloc/edit_word_state.dart';
import 'package:word_mate/presentation/widgets/add_word/topic_picker.dart';
import 'package:word_mate/presentation/widgets/add_word/word_card.dart';
import 'package:word_mate/presentation/widgets/add_word/word_pickers.dart';
import 'package:word_mate/presentation/widgets/add_word/word_sheet.dart';

Future<bool?> showEditWordBottomSheet(
  BuildContext context, {
  required Map<String, dynamic> cardData,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider(
      create: (_) => injector<EditWordBloc>()..add(InitEditWordEvent(cardData)),
      child: _EditWordSheetContent(cardData: cardData),
    ),
  );
}

class _EditWordSheetContent extends StatefulWidget {
  final Map<String, dynamic> cardData;

  const _EditWordSheetContent({required this.cardData});

  @override
  State<_EditWordSheetContent> createState() => _EditWordSheetContentState();
}

class _EditWordSheetContentState extends State<_EditWordSheetContent> {
  final FocusNode _wordFocusNode = FocusNode();
  final FocusNode _meaningFocusNode = FocusNode();
  late final _wordController = _controllerFor('word');
  late final _meaningController = _controllerFor('meaning');
  late final _exampleController = _controllerFor('example');

  TextEditingController _controllerFor(String field) =>
      TextEditingController(text: widget.cardData[field] as String? ?? '');

  @override
  void dispose() {
    _wordFocusNode.dispose();
    _meaningFocusNode.dispose();
    _wordController.dispose();
    _meaningController.dispose();
    _exampleController.dispose();
    super.dispose();
  }

  void _submit(EditWordState state) {
    if (state.isValid) {
      context.read<EditWordBloc>().add(const SubmitEditWordEvent());
    } else {
      (state.word.trim().isEmpty ? _wordFocusNode : _meaningFocusNode).requestFocus();
    }
  }

  void _onSuccess(BuildContext context, EditWordState state) {
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.wordUpdated),
        backgroundColor: context.palette.accentDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  String? _error(EditWordState state, AppLocalizations l10n) {
    if (state.status == EditWordStatus.duplicate) return l10n.wordAlreadyExists;
    if (state.status == EditWordStatus.failure) return l10n.failedToSaveWord;
    // Trạng thái chỉ có dữ liệu sau khi đọc xong thẻ
    if (state.isValid || state.cardId == 0) return null;
    return state.word.trim().isEmpty ? l10n.wordMissing : l10n.meaningMissing;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final bloc = context.read<EditWordBloc>();
    return BlocConsumer<EditWordBloc, EditWordState>(
      listenWhen: (prev, curr) => prev.status != curr.status && curr.status == EditWordStatus.success,
      listener: _onSuccess,
      builder: (context, state) {
        // Phiên âm đã lưu không còn đúng khi sửa sang từ khác
        final isSameWord = state.word.trim() == state.originalWord.trim();
        return WordSheet(
          title: l10n.editWord,
          error: _error(state, l10n),
          buttons: [
            SheetButton(
              label: l10n.save,
              isReady: state.isValid,
              isBusy: state.status == EditWordStatus.submitting,
              onPressed: () => _submit(state),
            ),
          ],
          children: [
            WordCard(
              word: _wordController,
              meaning: _meaningController,
              wordFocus: _wordFocusNode,
              meaningFocus: _meaningFocusNode,
              onWordChanged: (v) => bloc.add(UpdateEditWordTextEvent(v)),
              onMeaningChanged: (v) => bloc.add(UpdateEditMeaningTextEvent(v)),
              onSuggestionPicked: (type) {
                if (type != null && state.selectedType == null) bloc.add(SelectEditWordTypeEvent(type));
              },
              type: state.selectedType,
              status: Text(
                isSameWord ? state.ipa ?? '' : '',
                style: TextStyle(color: palette.positive, fontSize: 15.sp, fontWeight: FontWeight.w600),
              ),
              extra: Padding(
                padding: EdgeInsets.only(top: 8.h),
                child: WordCardField(
                  controller: _exampleController,
                  hint: l10n.exampleHint,
                  fontSize: 15,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  onChanged: (v) => bloc.add(UpdateEditExampleEvent(v)),
                ),
              ),
            ),
            WordTypePicker(
              selected: state.selectedType,
              onSelected: (type) => bloc.add(SelectEditWordTypeEvent(type)),
            ),
            TopicPicker(
              topics: state.topics,
              selected: state.selectedTopicId,
              onSelected: (id) => bloc.add(SelectEditTopicEvent(id)),
            ),
          ],
        );
      },
    );
  }
}
