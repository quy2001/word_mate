import 'package:equatable/equatable.dart';

enum EditWordStatus { initial, loading, submitting, success, failure, duplicate }

class EditWordState extends Equatable {
  final EditWordStatus status;
  final int cardId;
  final String word;
  final String originalWord;
  final String? originalType;
  final String originalExample;
  final String meaning;
  final String? selectedType;
  final int? selectedTopicId;
  final String? ipa;
  final String? audioPath;
  final String? example;
  final List<Map<String, dynamic>> topics;

  const EditWordState({
    this.status = EditWordStatus.initial,
    this.cardId = 0,
    this.word = '',
    this.originalWord = '',
    this.originalType,
    this.originalExample = '',
    this.meaning = '',
    this.selectedType,
    this.selectedTopicId,
    this.ipa,
    this.audioPath,
    this.example,
    this.topics = const [],
  });

  bool get isValid => word.trim().isNotEmpty && meaning.trim().isNotEmpty;

  /// Bỏ thông báo lỗi cũ khi người dùng sửa lại nội dung.
  EditWordStatus get statusAfterEdit =>
      status == EditWordStatus.duplicate || status == EditWordStatus.failure
          ? EditWordStatus.initial
          : status;

  EditWordState copyWith({
    EditWordStatus? status,
    int? cardId,
    String? word,
    String? originalWord,
    String? originalType,
    String? originalExample,
    String? meaning,
    String? selectedType,
    bool clearType = false,
    int? selectedTopicId,
    bool clearTopicId = false,
    String? ipa,
    String? audioPath,
    String? example,
    List<Map<String, dynamic>>? topics,
  }) {
    return EditWordState(
      status: status ?? this.status,
      cardId: cardId ?? this.cardId,
      word: word ?? this.word,
      originalWord: originalWord ?? this.originalWord,
      originalType: originalType ?? this.originalType,
      originalExample: originalExample ?? this.originalExample,
      meaning: meaning ?? this.meaning,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedTopicId: clearTopicId ? null : (selectedTopicId ?? this.selectedTopicId),
      ipa: ipa ?? this.ipa,
      audioPath: audioPath ?? this.audioPath,
      example: example ?? this.example,
      topics: topics ?? this.topics,
    );
  }

  @override
  List<Object?> get props => [
        status,
        cardId,
        word,
        originalWord,
        originalType,
        originalExample,
        meaning,
        selectedType,
        selectedTopicId,
        ipa,
        audioPath,
        example,
        topics,
      ];
}
