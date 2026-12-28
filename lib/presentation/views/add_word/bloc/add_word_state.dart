import 'package:equatable/equatable.dart';
import 'package:word_mate/domain/services/word_details.dart';

enum AddWordStatus { initial, loading, submitting, success, failure, duplicate }

enum LookupStatus { none, found, notFound }

class AddWordState extends Equatable {
  final AddWordStatus status;
  final String word;
  final String meaning;
  final String? selectedType;
  final int? selectedTopicId;
  final List<Map<String, dynamic>> topics;
  final LookupStatus lookupStatus;
  final WordDetails? details;

  /// Các từ đã lưu liên tiếp khi dùng "Lưu và thêm từ khác".
  final List<String> savedWords;

  const AddWordState({
    this.status = AddWordStatus.initial,
    this.word = '',
    this.meaning = '',
    this.selectedType,
    this.selectedTopicId,
    this.topics = const [],
    this.lookupStatus = LookupStatus.none,
    this.details,
    this.savedWords = const [],
  });

  bool get isValid => word.trim().isNotEmpty && meaning.trim().isNotEmpty;

  /// Bỏ thông báo lỗi cũ khi người dùng sửa lại nội dung.
  AddWordStatus get statusAfterEdit =>
      status == AddWordStatus.duplicate || status == AddWordStatus.failure
          ? AddWordStatus.initial
          : status;

  AddWordState copyWith({
    AddWordStatus? status,
    String? word,
    String? meaning,
    String? selectedType,
    int? selectedTopicId,
    List<Map<String, dynamic>>? topics,
    bool clearTopicId = false,
    bool clearType = false,
    LookupStatus? lookupStatus,
    WordDetails? details,
    List<String>? savedWords,
  }) {
    return AddWordState(
      status: status ?? this.status,
      word: word ?? this.word,
      meaning: meaning ?? this.meaning,
      selectedType: clearType ? null : (selectedType ?? this.selectedType),
      selectedTopicId: clearTopicId ? null : (selectedTopicId ?? this.selectedTopicId),
      topics: topics ?? this.topics,
      lookupStatus: lookupStatus ?? this.lookupStatus,
      details: details ?? this.details,
      savedWords: savedWords ?? this.savedWords,
    );
  }

  @override
  List<Object?> get props => [status, word, meaning, selectedType, selectedTopicId, topics, lookupStatus, details, savedWords];
}
