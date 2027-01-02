import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/injector.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/theme/app_palette.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_bloc.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_event.dart';
import 'package:word_mate/presentation/views/add_word/bloc/add_word_state.dart';
import 'package:word_mate/presentation/widgets/add_word/topic_picker.dart';
import 'package:word_mate/presentation/widgets/add_word/word_card.dart';
import 'package:word_mate/presentation/widgets/add_word/word_pickers.dart';
import 'package:word_mate/presentation/widgets/add_word/word_sheet.dart';

/// Shows the Add New Word bottom sheet.
/// Call this from the center nav button's onTap.
///
/// Trả về true nếu có ít nhất một từ được thêm, kể cả khi người dùng tự đóng sheet.
Future<bool> showAddWordBottomSheet(BuildContext context, {int? preSelectedTopicId, bool hideTopicSelector = false}) async {
  var hasSaved = false;
  final added = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: Colors.black.withValues(alpha: 0.65),
    backgroundColor: Colors.transparent,
    builder: (_) => BlocProvider(
      create: (_) => injector<AddWordBloc>(),
      child: _AddWordSheetContent(
        preSelectedTopicId: preSelectedTopicId,
        hideTopicSelector: hideTopicSelector,
        onSaved: () => hasSaved = true,
      ),
    ),
  );
  return hasSaved || added == true;
}

class _AddWordSheetContent extends StatefulWidget {
  final int? preSelectedTopicId;
  final bool hideTopicSelector;
  final VoidCallback onSaved;

  const _AddWordSheetContent({
    this.preSelectedTopicId,
    this.hideTopicSelector = false,
    required this.onSaved,
  });

  @override
  State<_AddWordSheetContent> createState() => _AddWordSheetContentState();
}

class _AddWordSheetContentState extends State<_AddWordSheetContent> {
  final FocusNode _wordFocusNode = FocusNode();
  final FocusNode _meaningFocusNode = FocusNode();
  final TextEditingController _wordController = TextEditingController();
  final TextEditingController _meaningController = TextEditingController();

  /// Đã bấm lưu khi còn thiếu ô: nhắc cho tới khi nhập đủ.
  bool _showsMissing = false;

  @override
  void initState() {
    super.initState();
    context.read<AddWordBloc>().add(LoadTopicsEvent(preSelectedTopicId: widget.preSelectedTopicId));
    // Đợi bảng trượt lên xong mới mở bàn phím để không bị giật
    Future.delayed(const Duration(milliseconds: 350), () {
      // Đang mở danh sách chủ đề thì không giật con trỏ về ô từ
      if (mounted && ModalRoute.of(context)!.isCurrent && !_meaningFocusNode.hasFocus) _wordFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _wordFocusNode.dispose();
    _meaningFocusNode.dispose();
    _wordController.dispose();
    _meaningController.dispose();
    super.dispose();
  }

  void _submit(AddWordState state, {bool addAnother = false}) {
    if (state.isValid) {
      context.read<AddWordBloc>().add(SubmitWordEvent(addAnother: addAnother));
      return;
    }
    setState(() => _showsMissing = true);
    (state.word.trim().isEmpty ? _wordFocusNode : _meaningFocusNode).requestFocus();
  }

  void _onSuccess(BuildContext context, AddWordState state) {
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.wordAdded),
        backgroundColor: context.palette.accentDeep,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  void _onSavedOne(BuildContext context, AddWordState state) {
    HapticFeedback.lightImpact();
    widget.onSaved();
    setState(() => _showsMissing = false);
    _wordController.clear();
    _meaningController.clear();
    _wordFocusNode.requestFocus();
  }

  String? _error(AddWordState state, AppLocalizations l10n) {
    if (state.status == AddWordStatus.duplicate) return l10n.wordAlreadyExists;
    if (state.status == AddWordStatus.failure) return l10n.failedToAddWord;
    if (!_showsMissing || state.isValid) return null;
    return state.word.trim().isEmpty ? l10n.wordMissing : l10n.meaningMissing;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<AddWordBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<AddWordBloc, AddWordState>(
          listenWhen: (prev, curr) => prev.status != curr.status && curr.status == AddWordStatus.success,
          listener: _onSuccess,
        ),
        BlocListener<AddWordBloc, AddWordState>(
          listenWhen: (prev, curr) => prev.savedWords.length != curr.savedWords.length,
          listener: _onSavedOne,
        ),
      ],
      child: BlocBuilder<AddWordBloc, AddWordState>(
        builder: (context, state) {
          final details = state.lookupStatus == LookupStatus.found ? state.details : null;
          final isBusy = state.status == AddWordStatus.submitting;
          return WordSheet(
            title: l10n.newWord,
            notice: state.savedWords.isEmpty
                ? null
                : l10n.wordSavedInline(state.savedWords.last, state.savedWords.length),
            error: _error(state, l10n),
            buttons: [
              SheetButton(
                label: l10n.saveAndAddAnother,
                isPrimary: false,
                isReady: state.isValid,
                isBusy: isBusy,
                onPressed: () => _submit(state, addAnother: true),
              ),
              SheetButton(
                label: l10n.addToWordy,
                isReady: state.isValid,
                isBusy: isBusy,
                onPressed: () => _submit(state),
              ),
            ],
            children: [
              WordCard(
                word: _wordController,
                meaning: _meaningController,
                wordFocus: _wordFocusNode,
                meaningFocus: _meaningFocusNode,
                onWordChanged: (v) => bloc.add(UpdateWordEvent(v)),
                onMeaningChanged: (v) => bloc.add(UpdateMeaningEvent(v)),
                onSuggestionPicked: (type) {
                  if (type != null && state.selectedType == null) bloc.add(SelectWordTypeEvent(type));
                },
                type: state.selectedType,
                status: _LookupLine(state),
              ),
              WordTypePicker(
                selected: state.selectedType,
                onSelected: (type) => bloc.add(SelectWordTypeEvent(type)),
              ),
              SenseList(
                senses: details?.senses ?? const [],
                selected: state.selectedType,
                onSelected: (type) => bloc.add(SelectWordTypeEvent(type)),
              ),
              if (!widget.hideTopicSelector)
                TopicPicker(
                  topics: state.topics,
                  selected: state.selectedTopicId,
                  onSelected: (id) => bloc.add(SelectTopicEvent(id)),
                  onCreate: (name) => bloc.add(AddNewTopicEvent(name)),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Phiên âm tra được, hoặc báo từ điển không có từ này.
class _LookupLine extends StatelessWidget {
  final AddWordState state;

  const _LookupLine(this.state);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final ipa = state.details?.ipa ?? '';
    final isFound = state.lookupStatus == LookupStatus.found;
    final text = switch (state.lookupStatus) {
      LookupStatus.none => l10n.autoDetailsHint,
      LookupStatus.notFound => l10n.lookupNotFound,
      LookupStatus.found => ipa,
    };
    return Semantics(
      liveRegion: state.lookupStatus != LookupStatus.none,
      child: Text(
        text,
        style: TextStyle(
          color: isFound ? palette.positive : palette.ink.withValues(alpha: 0.7),
          fontSize: isFound ? 15.sp : 13.sp,
          fontWeight: isFound ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );
  }
}
