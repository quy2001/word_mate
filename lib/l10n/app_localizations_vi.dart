// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get registerSubtitle => 'Người bạn đồng hành học từ vựng ✨';

  @override
  String get avatarFox => 'Cáo';

  @override
  String get avatarOctopus => 'Bạch tuộc';

  @override
  String get avatarMoon => 'Mặt trăng';

  @override
  String get avatarThunder => 'Tia chớp';

  @override
  String get avatarDarts => 'Phi tiêu';

  @override
  String get avatarBooks => 'Chồng sách';

  @override
  String get enterNicknameHint => 'Nhập tên của bạn ở trên để bắt đầu nhé.';

  @override
  String get decreaseGoal => 'Giảm mục tiêu';

  @override
  String get increaseGoal => 'Tăng mục tiêu';

  @override
  String get changeStyle => 'Đổi giao diện';

  @override
  String get taskReviewLater => 'Ôn lại khi từ đến hạn';

  @override
  String get wordPacks => 'Bộ từ có sẵn';

  @override
  String get wordPacksHint => '200 từ thông dụng kèm câu mẫu song ngữ';

  @override
  String get choosePack => 'Chọn bộ từ có sẵn';

  @override
  String get viewPack => 'Xem bộ từ có sẵn';

  @override
  String packProgress(int saved, int count) {
    return 'Đã có $saved/$count từ';
  }

  @override
  String get packNote =>
      'Mỗi ngày app chỉ đưa ra một phần từ mới theo mục tiêu của bạn, không dồn một lúc.';

  @override
  String get selectAll => 'Chọn tất cả';

  @override
  String get deselectAll => 'Bỏ chọn tất cả';

  @override
  String selectedWords(int count) {
    return 'Đã chọn $count từ';
  }

  @override
  String addPackWords(int count) {
    return 'Thêm $count từ';
  }

  @override
  String get alreadySaved => 'Đã có';

  @override
  String get packComplete => 'Bạn đã có đủ bộ từ này';

  @override
  String packAdded(int count, String topic) {
    return 'Đã thêm $count từ vào chủ đề $topic.';
  }

  @override
  String get chooseAvatar => 'Chọn ảnh đại diện';

  @override
  String get whatShouldWeCallYou => 'Bạn muốn được gọi là gì?';

  @override
  String get nicknameHint => 'Biệt danh của bạn...';

  @override
  String get saving => 'Đang lưu...';

  @override
  String get letsGo => 'Bắt đầu nào';

  @override
  String get setDailyGoal => 'Đặt mục tiêu hàng ngày 🎯';

  @override
  String get howManyWords => 'Bạn sẽ học bao nhiêu từ mỗi ngày?';

  @override
  String get starting => 'Đang bắt đầu...';

  @override
  String get startLearning => 'Bắt đầu học';

  @override
  String wordsPerDay(int count) {
    return 'từ mỗi ngày';
  }

  @override
  String wordsPerMonth(int count) {
    return '📅 Tương đương ~$count từ mỗi tháng!';
  }

  @override
  String get goodMorning => 'Chào buổi sáng';

  @override
  String get goodAfternoon => 'Chào buổi chiều';

  @override
  String get goodEvening => 'Chào buổi tối';

  @override
  String get todaysGoal => 'Mục tiêu hôm nay';

  @override
  String get goalCrushed => 'Bạn đã hoàn thành mục tiêu! 🎉';

  @override
  String almostThere(int remaining) {
    return 'Sắp xong rồi! Chỉ còn $remaining từ mới nữa.';
  }

  @override
  String get dayStreak => 'CHUỖI NGÀY';

  @override
  String get wordsSaved => 'TỪ ĐÃ LƯU';

  @override
  String get dueForReview => 'Cần ôn tập';

  @override
  String wordsPending(int count) {
    return '$count từ đang chờ';
  }

  @override
  String get noWordsDue => 'Không có từ nào cần ôn! 🎉';

  @override
  String get startReview => 'Bắt đầu ôn tập';

  @override
  String get popularTopics => 'Chủ đề phổ biến';

  @override
  String get searchTopics => 'Tìm chủ đề...';

  @override
  String get failedToLoadTopics => 'Không thể tải danh sách chủ đề';

  @override
  String get deleteTopic => 'Xoá chủ đề';

  @override
  String deleteTopicConfirm(String topicName) {
    return 'Bạn có chắc muốn xoá \"$topicName\"? Các từ trong chủ đề này sẽ không bị xoá.';
  }

  @override
  String get cancel => 'Huỷ';

  @override
  String get delete => 'Xoá';

  @override
  String get newTopic => 'Chủ đề mới';

  @override
  String get topicName => 'Tên chủ đề';

  @override
  String get topicNameHint => 'VD: Học thuật, Du lịch...';

  @override
  String get chooseThemeColor => 'Chọn màu chủ đề';

  @override
  String get createTopic => 'Tạo chủ đề';

  @override
  String wordsCount(int count) {
    return '$count từ';
  }

  @override
  String get searchWord => 'Tìm từ...';

  @override
  String get failedToLoadVocab => 'Không thể tải danh sách từ vựng.';

  @override
  String get noWordsFound => 'Không tìm thấy từ nào.';

  @override
  String get cannotPlayAudio => 'Không thể phát âm thanh! 🔊';

  @override
  String timeSeconds(int count) {
    return '$count giây';
  }

  @override
  String timeMinutes(int count) {
    return '$count phút';
  }

  @override
  String timeHours(int count) {
    return '$count giờ';
  }

  @override
  String timeDays(int count) {
    return '$count ngày';
  }

  @override
  String timeMonths(int count) {
    return '$count tháng';
  }

  @override
  String timeYears(int count) {
    return '$count năm';
  }

  @override
  String get learning => 'Đang học';

  @override
  String get mastered => 'Đã biết';

  @override
  String get completed => 'Bạn đã hoàn thành!';

  @override
  String get goBack => 'Trở về';

  @override
  String get failedToLoadCards => 'Không thể tải thẻ.';

  @override
  String get newWord => 'Từ mới ✨';

  @override
  String get enterWord => 'Nhập từ...';

  @override
  String get meaningHint => 'Nghĩa tiếng Việt...';

  @override
  String get wordAdded => 'Đã thêm từ thành công! ✨';

  @override
  String get failedToAddWord => 'Không thể thêm từ. Vui lòng thử lại.';

  @override
  String get wordAlreadyExists => 'Từ này đã có trong danh sách của bạn.';

  @override
  String get wordType => 'Loại từ';

  @override
  String get topics => 'Chủ đề';

  @override
  String get chooseTopic => 'Chọn chủ đề';

  @override
  String get topicNameHint2 => 'Tên chủ đề...';

  @override
  String get add => 'Thêm';

  @override
  String get addToWordy => 'Thêm từ ✨';

  @override
  String get addTopic => 'Thêm chủ đề';

  @override
  String get settings => 'Cài đặt';

  @override
  String get defaultNickname => 'Học viên';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get english => 'Tiếng Anh';

  @override
  String get vietnamese => 'Tiếng Việt';

  @override
  String get home => 'Trang chủ';

  @override
  String get navStats => 'Thống kê';

  @override
  String get wordDetail => 'Chi tiết từ';

  @override
  String get example => 'VÍ DỤ';

  @override
  String get reviewStreak => 'CHUỖI ÔN TẬP';

  @override
  String get memoryLevel => 'MỨC ĐỘ GHI NHỚ';

  @override
  String nextInDays(int days) {
    return 'Tiếp theo: $days ngày nữa';
  }

  @override
  String get nextToday => 'Tiếp theo: Hôm nay';

  @override
  String get nextTomorrow => 'Tiếp theo: Ngày mai';

  @override
  String get edit => 'Sửa';

  @override
  String get confirmDelete => 'Xác nhận xoá';

  @override
  String get deleteWordConfirm => 'Bạn có chắc muốn xoá từ này không?';

  @override
  String get wordDeleted => 'Đã xoá từ thành công';

  @override
  String get otherTopic => 'Khác';

  @override
  String get profile => 'Hồ sơ';

  @override
  String get wordMateLearner => 'Học viên Word Mate';

  @override
  String get targetWordsPerDay => 'Mục tiêu từ/ngày';

  @override
  String get noExample => 'Không có ví dụ';

  @override
  String get weeklyActivity => 'Hoạt động hàng tuần';

  @override
  String reviewsCount(int count) {
    return '$count lượt ôn';
  }

  @override
  String get accuracy => 'Độ chính xác';

  @override
  String get dueToday => 'Cần ôn hôm nay';

  @override
  String get daysInARow => 'ngày liên tiếp';

  @override
  String get totalVocabulary => 'tổng số từ';

  @override
  String get retentionSolid => 'ghi nhớ vững';

  @override
  String get inProgress => 'đang rèn luyện';

  @override
  String get typeNoun => 'Danh từ';

  @override
  String get typeVerb => 'Động từ';

  @override
  String get typeAdj => 'Tính từ';

  @override
  String get typeAdv => 'Trạng từ';

  @override
  String get typeOther => 'Khác';

  @override
  String get topicCommunication => 'Giao tiếp';

  @override
  String get topicDailyLife => 'Đời sống';

  @override
  String get topicWork => 'Công việc';

  @override
  String get topicTravel => 'Du lịch';

  @override
  String get topicAcademic => 'Học thuật';

  @override
  String get save => 'Lưu';

  @override
  String get editWord => 'Sửa từ';

  @override
  String get wordUpdated => 'Đã lưu thay đổi! ✨';

  @override
  String get retry => 'Thử lại';

  @override
  String get listen => 'Nghe phát âm';

  @override
  String get listenSlowly => 'Nghe chậm';

  @override
  String get close => 'Đóng';

  @override
  String get undo => 'Hoàn tác';

  @override
  String get notRemembered => 'Chưa nhớ';

  @override
  String get remembered => 'Đã nhớ';

  @override
  String get flipHint => 'Chạm vào thẻ để xem nghĩa';

  @override
  String get cardHint => 'Gợi ý';

  @override
  String recallStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nhớ đúng $count lần liên tiếp',
      zero: 'Chưa nhớ đúng lần nào gần đây',
    );
    return '$_temp0';
  }

  @override
  String get swipeHint => 'Vuốt trái, phải hoặc bấm nút bên dưới';

  @override
  String sessionResult(int known, int total) {
    return 'Bạn nhớ $known/$total từ';
  }

  @override
  String restudyUnknown(int count) {
    return 'Học lại $count từ chưa nhớ';
  }

  @override
  String get emptyTopicTitle => 'Chưa có từ nào';

  @override
  String get emptyTopicMessage => 'Thêm vài từ để bắt đầu học nhé.';

  @override
  String get study => 'Học';

  @override
  String goalNotStarted(int remaining) {
    return 'Bắt đầu thôi! Hôm nay học $remaining từ mới nhé.';
  }

  @override
  String goalInProgress(int remaining) {
    return 'Còn $remaining từ mới nữa là đạt mục tiêu.';
  }

  @override
  String get welcomeTitle => 'Bắt đầu bộ từ của bạn';

  @override
  String get welcomeMessage =>
      'Chọn một bộ từ có sẵn hoặc tự thêm từ. App sẽ xếp lịch ôn đúng lúc để bạn nhớ lâu.';

  @override
  String get addFirstWord => 'Thêm từ đầu tiên';

  @override
  String get editTopic => 'Sửa chủ đề';

  @override
  String get lookupNotFound =>
      'Từ điển không có từ này. Bạn kiểm tra lại chính tả nhé.';

  @override
  String get dailyReminder => 'Nhắc học hằng ngày';

  @override
  String get reminderOff => 'Nhận thông báo khi đến giờ ôn từ';

  @override
  String get reminderTime => 'Giờ nhắc';

  @override
  String get reminderDenied =>
      'Thông báo đang bị tắt. Bạn hãy bật cho Word Mate trong cài đặt của máy.';

  @override
  String get reminderFailed => 'Không đặt được lịch nhắc. Vui lòng thử lại.';

  @override
  String get reminderTitle => 'Đến giờ học từ vựng rồi';

  @override
  String reminderDue(int count) {
    return 'Có $count từ đang chờ bạn ôn.';
  }

  @override
  String get reminderNoDue => 'Thêm vài từ mới để giữ chuỗi ngày học nhé.';

  @override
  String get yourData => 'Dữ liệu của bạn';

  @override
  String get exportWords => 'Sao lưu ra file';

  @override
  String get exportWordsHint => 'File CSV gồm từ vựng và tiến độ học';

  @override
  String get importWords => 'Nhập từ file';

  @override
  String get importWordsHint => 'Khôi phục bản sao lưu hoặc thêm danh sách từ';

  @override
  String exportDone(int count) {
    return 'Đã lưu $count từ vào file.';
  }

  @override
  String get exportEmpty => 'Chưa có từ nào để sao lưu.';

  @override
  String get exportFailed => 'Không lưu được file. Vui lòng thử lại.';

  @override
  String importConfirmTitle(int count) {
    return 'Nhập $count từ?';
  }

  @override
  String get importConfirmMessage => 'Từ đã có trong app sẽ được giữ nguyên.';

  @override
  String get importAction => 'Nhập';

  @override
  String importDone(int added) {
    return 'Đã thêm $added từ.';
  }

  @override
  String importSkipped(int count) {
    return 'Bỏ qua $count từ đã có.';
  }

  @override
  String importInvalid(int count) {
    return 'Bỏ qua $count dòng thiếu từ hoặc nghĩa.';
  }

  @override
  String get importFailed =>
      'Không đọc được file. Hãy chọn file CSV (UTF-8) có cột từ và cột nghĩa.';

  @override
  String get importNothing => 'File không có từ nào để nhập.';

  @override
  String get startupFailed =>
      'Không mở được dữ liệu học của bạn. Hãy thử lại, hoặc khởi động lại máy. Đừng gỡ app, vì gỡ sẽ mất dữ liệu.';

  @override
  String get failedToLoadData => 'Không tải được dữ liệu của bạn.';

  @override
  String get failedToSaveWord => 'Không lưu được thay đổi. Vui lòng thử lại.';

  @override
  String get failedToDeleteWord => 'Không xoá được từ này. Vui lòng thử lại.';

  @override
  String continueReview(int count) {
    return 'Ôn tiếp (còn $count từ)';
  }

  @override
  String get topicNameTaken => 'Bạn đã có chủ đề tên này rồi.';

  @override
  String get saveAndAddAnother => 'Lưu và thêm từ khác';

  @override
  String wordSavedInline(String word, int count) {
    return 'Đã thêm “$word”. Lần này: $count từ';
  }

  @override
  String get exampleHint => 'Câu ví dụ (không bắt buộc)';

  @override
  String newWordsLater(int count) {
    return 'Còn $count từ mới để dành cho những ngày sau.';
  }

  @override
  String get learnMoreNew => 'Học thêm từ mới';

  @override
  String get dailyGoalHint => 'Mỗi ngày app cho học tối đa từng này từ mới.';

  @override
  String learnedToday(int count, int goal) {
    return 'Đã học $count/$goal từ mới';
  }

  @override
  String goalNeedsWords(int remaining) {
    return 'Còn thiếu $remaining từ. Thêm từ mới để học tiếp nhé.';
  }

  @override
  String get learnedOfSaved => 'ĐÃ HỌC / ĐÃ LƯU';

  @override
  String get appearance => 'Giao diện và widget';

  @override
  String get styleSection => 'Giao diện';

  @override
  String get styleClassic => 'Mặc định';

  @override
  String get styleTerrace => 'Ruộng bậc thang';

  @override
  String get styleBay => 'Vịnh Hạ Long';

  @override
  String get styleOldTown => 'Phố cổ Hội An';

  @override
  String get styleRiverNight => 'Đêm hoa đăng';

  @override
  String get followClock => 'Tự đổi theo giờ';

  @override
  String get followClockHint =>
      'Sáng ruộng bậc thang, trưa vịnh Hạ Long, chiều phố cổ Hội An, tối đêm hoa đăng';

  @override
  String get followClockOff => 'Đã tắt tự đổi giao diện theo giờ.';

  @override
  String get homeWidgets => 'Widget trang chủ';

  @override
  String get homeWidgetsHint =>
      'Bật widget bạn cần, kéo tay nắm để đổi thứ tự.';

  @override
  String get homeWidgetsScene =>
      'Bốn giao diện có cảnh dùng chung cách sắp xếp này.';

  @override
  String get homeWidgetsReset => 'Khôi phục mặc định';

  @override
  String get homeEmpty => 'Bạn đang tắt hết widget trên trang chủ.';

  @override
  String get homeCustomize => 'Chọn widget';

  @override
  String get widgetGreeting => 'Lời chào';

  @override
  String get widgetReview => 'Cần ôn tập';

  @override
  String get widgetGoal => 'Mục tiêu hôm nay';

  @override
  String get widgetStats => 'Chuỗi ngày và số từ';

  @override
  String get widgetWords => 'Từ hôm nay';

  @override
  String get widgetTasks => '3 việc hôm nay';

  @override
  String get widgetProgress => 'Tiến độ trong tuần';

  @override
  String get widgetTree => 'Cây từ vựng';

  @override
  String get today => 'Hôm nay';

  @override
  String get wordsLearnedLabel => 'từ đã học';

  @override
  String learnedPill(int count, int goal) {
    return 'Đã học $count/$goal từ';
  }

  @override
  String get filterAll => 'Tất cả';

  @override
  String get filterTodo => 'Cần học';

  @override
  String get filterDone => 'Đã xong';

  @override
  String get wordNew => 'Từ mới';

  @override
  String get wordDue => 'Cần ôn';

  @override
  String get wordDone => 'Đã xong';

  @override
  String moreWords(int count) {
    return 'và $count từ nữa';
  }

  @override
  String get noTodoWords => 'Bạn đã học hết phần hôm nay.';

  @override
  String get noDoneWords => 'Bạn chưa học từ nào hôm nay.';

  @override
  String get noWordsToday => 'Hôm nay chưa có từ nào cần học.';

  @override
  String tasksSummary(int done, int left) {
    return '$done xong, còn $left';
  }

  @override
  String get tasksAllDone => 'Xong cả 3 việc rồi!';

  @override
  String taskReview(int count) {
    return 'Ôn $count từ đến hạn';
  }

  @override
  String get taskReviewDone => 'Ôn hết từ đến hạn';

  @override
  String taskLearn(int count) {
    return 'Học $count từ mới';
  }

  @override
  String get taskAdd => 'Thêm một từ mới';

  @override
  String get newWordsTodayLabel => 'từ mới hôm nay';

  @override
  String get goalReached => 'Đã đạt mục tiêu';

  @override
  String goalLeft(int count) {
    return 'Còn $count từ';
  }

  @override
  String treeLevel(int level, int xp, int next) {
    return 'Cấp $level, còn $xp XP để lên cấp $next';
  }

  @override
  String treeXp(int xp, int total) {
    return '$xp/$total XP';
  }

  @override
  String treeToday(int xp) {
    return 'Hôm nay +$xp XP';
  }

  @override
  String get treeHint => 'Mỗi lượt ôn được 10 XP';

  @override
  String streakDays(int count) {
    return 'Chuỗi $count ngày';
  }

  @override
  String get phoneWidgets => 'Widget màn hình chính điện thoại';

  @override
  String get phoneWidgetsHint =>
      'Xem tiến độ và từ vựng mà không cần mở app. Widget theo giao diện bạn đang chọn.';

  @override
  String get phoneWidgetToday => 'Hôm nay';

  @override
  String get phoneWidgetTodayHint => 'Từ đã học, từ cần ôn và chuỗi ngày';

  @override
  String get phoneWidgetWord => 'Từ của bạn';

  @override
  String get phoneWidgetWordHint => 'Mỗi giờ hiện một từ kèm nghĩa';

  @override
  String get phoneWidgetAddIos =>
      'Chạm giữ màn hình chính, chọn Sửa rồi Thêm widget và tìm Word Mate.';

  @override
  String get phoneWidgetAddAndroid =>
      'Chạm giữ màn hình chính, chọn Widget và tìm Word Mate.';

  @override
  String widgetDue(int count) {
    return '$count từ cần ôn';
  }

  @override
  String get widgetNothingDue => 'Đã ôn hết';

  @override
  String get wordFieldLabel => 'Từ tiếng Anh';

  @override
  String get meaningFieldLabel => 'Nghĩa';

  @override
  String get pickSense => 'Chạm nghĩa đúng để chọn loại từ';

  @override
  String get autoDetailsHint => 'Phiên âm và ví dụ sẽ tự thêm';

  @override
  String get wordMissing => 'Bạn nhập từ tiếng Anh trước nhé.';

  @override
  String get meaningMissing => 'Bạn nhập thêm nghĩa nữa nhé.';

  @override
  String get meaningSuggestions => 'Gợi ý nghĩa';

  @override
  String get dictionarySource =>
      'Dữ liệu từ điển: Wiktionary, WordNet, CMUdict, Tatoeba. Chạm để xem giấy phép.';

  @override
  String get widgetPractice => 'Luyện tập';

  @override
  String get practiceExercises => 'Làm bài tập';

  @override
  String get practiceExercisesHint =>
      'Trắc nghiệm, nghe viết, điền từ, xếp câu';

  @override
  String get practiceSentences => 'Đặt câu';

  @override
  String get practiceSentencesHint => 'Dùng từ mới vào câu của chính bạn';

  @override
  String get practiceTheseWords => 'Làm bài tập với các từ này';

  @override
  String get studyModeTitle => 'Bạn muốn học kiểu nào?';

  @override
  String get studyFlashCards => 'Lật thẻ';

  @override
  String get studyFlashCardsHint => 'Nhìn từ, nhớ nghĩa rồi lật thẻ xem lại';

  @override
  String get listenSentence => 'Nghe câu này';

  @override
  String get listenSentenceSlowly => 'Nghe chậm câu này';

  @override
  String get askIntroduce => 'Từ mới, bạn xem qua nhé';

  @override
  String get askMeaning => 'Từ này nghĩa là gì?';

  @override
  String get askWord => 'Từ nào có nghĩa này?';

  @override
  String get askCloze => 'Chọn từ điền vào chỗ trống';

  @override
  String get askListen => 'Nghe và viết lại từ';

  @override
  String get askType => 'Viết từ tiếng Anh có nghĩa này';

  @override
  String get askArrange => 'Xếp các chữ thành câu';

  @override
  String get answerHint => 'Từ tiếng Anh...';

  @override
  String startsWithHint(String letter, int count) {
    return 'Bắt đầu bằng “$letter”, $count chữ cái';
  }

  @override
  String get checkAnswer => 'Kiểm tra';

  @override
  String get dontKnow => 'Mình không nhớ';

  @override
  String get cannotListen => 'Không nghe được lúc này';

  @override
  String get answerClose => 'Gần đúng rồi, bạn xem lại chính tả nhé.';

  @override
  String get answerCorrect => 'Đúng rồi!';

  @override
  String get answerWrong => 'Chưa đúng. Đáp án là:';

  @override
  String get continueLabel => 'Tiếp tục';

  @override
  String get practiceDone => 'Bạn đã làm xong bài tập!';

  @override
  String practiceResult(int known, int total) {
    return 'Đúng $known/$total từ';
  }

  @override
  String practiceRetry(int count) {
    return 'Luyện lại $count từ làm sai';
  }

  @override
  String get useTheseWords => 'Đặt câu với các từ này';

  @override
  String get practiceEmpty => 'Chưa có từ nào để luyện';

  @override
  String get practiceEmptyMessage => 'Bạn thêm vài từ mới rồi quay lại nhé.';

  @override
  String get writeWithWord => 'Viết một câu có dùng từ này';

  @override
  String get sampleSentences => 'Câu mẫu';

  @override
  String get changeIdea => 'Đổi gợi ý';

  @override
  String get idea1 => 'Kể một việc bạn vừa làm gần đây.';

  @override
  String get idea2 => 'Nói về nơi bạn sống hoặc làm việc.';

  @override
  String get idea3 => 'Viết một câu bạn sẽ hỏi bạn bè.';

  @override
  String get idea4 => 'Nói một điều bạn thích hoặc không thích.';

  @override
  String get idea5 => 'Kể một kế hoạch trong tuần này.';

  @override
  String get idea6 => 'Tả một người bạn quen.';

  @override
  String get sentenceHint => 'Câu tiếng Anh của bạn...';

  @override
  String checkUsesWord(String word) {
    return 'Có dùng “$word”';
  }

  @override
  String checkLength(int count) {
    return 'Dài từ $count chữ trở lên';
  }

  @override
  String get checkTidy => 'Viết hoa đầu câu, có dấu cuối câu';

  @override
  String checkSpelling(String words) {
    return 'Từ điển không có: $words. Bạn xem lại chính tả nhé.';
  }

  @override
  String get grammarNote =>
      'App chưa chấm được ngữ pháp. Bạn so với câu mẫu để tự sửa nhé.';

  @override
  String get saveSentence => 'Lưu câu';

  @override
  String get skip => 'Bỏ qua từ này';

  @override
  String get nextWord => 'Từ tiếp theo';

  @override
  String get finish => 'Xong';

  @override
  String get sentenceSaved => 'Đã lưu câu của bạn';

  @override
  String sentencesDone(int count) {
    return 'Bạn đã đặt được $count câu!';
  }

  @override
  String get sentencesDoneMessage =>
      'Các câu được lưu trong phần chi tiết của từng từ.';

  @override
  String get sentencesNone => 'Lần này bạn chưa đặt câu nào';

  @override
  String get yourSentences => 'Câu của bạn';

  @override
  String get noOwnSentences => 'Bạn chưa đặt câu nào với từ này.';

  @override
  String get deleteSentence => 'Xoá câu này';

  @override
  String get sentenceDeleted => 'Đã xoá câu';

  @override
  String startupDamaged(String time, int count) {
    return 'Không mở được dữ liệu học, có thể file đã hỏng. App có bản tự sao lưu lúc $time, gồm $count từ.';
  }

  @override
  String startupMissing(String time, int count) {
    return 'Không thấy dữ liệu học trước đây của bạn. App có bản tự sao lưu lúc $time, gồm $count từ.';
  }

  @override
  String get restoreBackup => 'Khôi phục bản này';

  @override
  String get restoreFailed => 'Không khôi phục được. Vui lòng thử lại.';

  @override
  String get startFresh => 'Bắt đầu lại từ đầu';

  @override
  String get startFreshHint =>
      'Nếu bắt đầu lại, bạn vẫn có thể lấy lại từ cũ trong Cài đặt trong vài ngày tới.';

  @override
  String get autoBackup => 'Tự sao lưu';

  @override
  String get autoBackupHint => 'App tự lưu khi bạn đã có từ vựng';

  @override
  String autoBackupLast(String time) {
    return 'Gần nhất: $time';
  }

  @override
  String get autoBackupNote =>
      'Chọn một bản để lấy lại những từ đang thiếu. Các bản này nằm trong máy và sẽ mất nếu gỡ app; hãy dùng “Sao lưu ra file” để giữ lâu dài.';

  @override
  String autoBackupWords(int count) {
    return '$count từ';
  }

  @override
  String get autoBackupFailed =>
      'Không đọc được bản sao lưu này. Hãy chọn bản khác.';
}
