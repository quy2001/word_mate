// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get registerSubtitle => 'Your English vocab companion ✨';

  @override
  String get avatarFox => 'Fox';

  @override
  String get avatarOctopus => 'Octopus';

  @override
  String get avatarMoon => 'Moon';

  @override
  String get avatarThunder => 'Lightning';

  @override
  String get avatarDarts => 'Darts';

  @override
  String get avatarBooks => 'Books';

  @override
  String get enterNicknameHint => 'Enter your name above to get started.';

  @override
  String get decreaseGoal => 'Lower goal';

  @override
  String get increaseGoal => 'Raise goal';

  @override
  String get changeStyle => 'Change style';

  @override
  String get taskReviewLater => 'Review words when they are due';

  @override
  String get wordPacks => 'Ready-made word packs';

  @override
  String get wordPacksHint => '200 common words with example sentences';

  @override
  String get choosePack => 'Choose a word pack';

  @override
  String get viewPack => 'View the word pack';

  @override
  String packProgress(int saved, int count) {
    return '$saved/$count words added';
  }

  @override
  String get packNote =>
      'You get only a few new words a day, based on your goal, so it never piles up.';

  @override
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Clear selection';

  @override
  String selectedWords(int count) {
    return '$count selected';
  }

  @override
  String addPackWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Add $_temp0';
  }

  @override
  String get alreadySaved => 'Added';

  @override
  String get packComplete => 'You have every word in this pack';

  @override
  String packAdded(int count, String topic) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Added $_temp0 to $topic.';
  }

  @override
  String get chooseAvatar => 'Choose your avatar';

  @override
  String get whatShouldWeCallYou => 'What should we call you?';

  @override
  String get nicknameHint => 'Your nickname...';

  @override
  String get saving => 'Saving...';

  @override
  String get letsGo => 'Let\'s go';

  @override
  String get setDailyGoal => 'Set your daily goal 🎯';

  @override
  String get howManyWords => 'How many words will you learn each day?';

  @override
  String get starting => 'Starting...';

  @override
  String get startLearning => 'Start Learning';

  @override
  String wordsPerDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'words per day',
      one: 'word per day',
    );
    return '$_temp0';
  }

  @override
  String wordsPerMonth(int count) {
    return '📅 That\'s ~$count words a month!';
  }

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get todaysGoal => 'Today\'s Goal';

  @override
  String get goalCrushed => 'You\'ve crushed your goal! 🎉';

  @override
  String almostThere(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining more new words',
      one: '1 more new word',
    );
    return 'Almost there! Just $_temp0.';
  }

  @override
  String get dayStreak => 'DAY STREAK';

  @override
  String get wordsSaved => 'WORDS SAVED';

  @override
  String get dueForReview => 'Due for Review';

  @override
  String wordsPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0 pending';
  }

  @override
  String get noWordsDue => 'No words due! 🎉';

  @override
  String get startReview => 'Start Review';

  @override
  String get popularTopics => 'Popular Topics';

  @override
  String get searchTopics => 'Search topics...';

  @override
  String get failedToLoadTopics => 'Failed to load topics';

  @override
  String get deleteTopic => 'Delete Topic';

  @override
  String deleteTopicConfirm(String topicName) {
    return 'Are you sure you want to delete \"$topicName\"? The words in this topic will not be deleted.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get newTopic => 'New Topic';

  @override
  String get topicName => 'Topic Name';

  @override
  String get topicNameHint => 'e.g., Academic, Travel...';

  @override
  String get chooseThemeColor => 'Choose a theme color';

  @override
  String get createTopic => 'Create Topic';

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get searchWord => 'Search word...';

  @override
  String get failedToLoadVocab => 'Failed to load vocabulary list.';

  @override
  String get noWordsFound => 'No words found.';

  @override
  String get cannotPlayAudio => 'Cannot play audio! 🔊';

  @override
  String timeSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seconds',
      one: '1 second',
    );
    return '$_temp0';
  }

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String timeDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String timeMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String timeYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get learning => 'Learning';

  @override
  String get mastered => 'Mastered';

  @override
  String get completed => 'You have completed!';

  @override
  String get goBack => 'Go Back';

  @override
  String get failedToLoadCards => 'Failed to load cards.';

  @override
  String get newWord => 'New Word ✨';

  @override
  String get enterWord => 'Enter word...';

  @override
  String get meaningHint => 'Enter meaning...';

  @override
  String get wordAdded => 'Word added successfully! ✨';

  @override
  String get failedToAddWord => 'Failed to add word. Please try again.';

  @override
  String get wordAlreadyExists => 'This word is already in your list.';

  @override
  String get wordType => 'Word Type';

  @override
  String get topics => 'Topics';

  @override
  String get chooseTopic => 'Choose a topic';

  @override
  String get topicNameHint2 => 'Topic name...';

  @override
  String get add => 'Add';

  @override
  String get addToWordy => 'Add word ✨';

  @override
  String get addTopic => 'Add Topic';

  @override
  String get settings => 'Settings';

  @override
  String get defaultNickname => 'Learner';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get vietnamese => 'Vietnamese';

  @override
  String get home => 'Home';

  @override
  String get navStats => 'Stats';

  @override
  String get wordDetail => 'Word Detail';

  @override
  String get example => 'EXAMPLE';

  @override
  String get reviewStreak => 'REVIEW STREAK';

  @override
  String get memoryLevel => 'MEMORY LEVEL';

  @override
  String nextInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'Next: in $_temp0';
  }

  @override
  String get nextToday => 'Next: Today';

  @override
  String get nextTomorrow => 'Next: Tomorrow';

  @override
  String get edit => 'Edit';

  @override
  String get confirmDelete => 'Confirm Delete';

  @override
  String get deleteWordConfirm => 'Are you sure you want to delete this word?';

  @override
  String get wordDeleted => 'Word deleted successfully';

  @override
  String get otherTopic => 'Other';

  @override
  String get profile => 'Profile';

  @override
  String get wordMateLearner => 'Word Mate Learner';

  @override
  String get targetWordsPerDay => 'Target words/day';

  @override
  String get noExample => 'No example';

  @override
  String get weeklyActivity => 'Weekly Activity';

  @override
  String reviewsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get accuracy => 'Accuracy';

  @override
  String get dueToday => 'Due Today';

  @override
  String get daysInARow => 'days in a row';

  @override
  String get totalVocabulary => 'total vocabulary';

  @override
  String get retentionSolid => 'well remembered';

  @override
  String get inProgress => 'in progress';

  @override
  String get typeNoun => 'Noun';

  @override
  String get typeVerb => 'Verb';

  @override
  String get typeAdj => 'Adj';

  @override
  String get typeAdv => 'Adv';

  @override
  String get typeOther => 'Other';

  @override
  String get topicCommunication => 'Communication';

  @override
  String get topicDailyLife => 'Daily Life';

  @override
  String get topicWork => 'Work & Career';

  @override
  String get topicTravel => 'Travel';

  @override
  String get topicAcademic => 'Academic & IELTS';

  @override
  String get save => 'Save';

  @override
  String get editWord => 'Edit word';

  @override
  String get wordUpdated => 'Changes saved! ✨';

  @override
  String get retry => 'Try again';

  @override
  String get listen => 'Listen';

  @override
  String get listenSlowly => 'Listen slowly';

  @override
  String get close => 'Close';

  @override
  String get undo => 'Undo';

  @override
  String get notRemembered => 'Don\'t know';

  @override
  String get remembered => 'Know it';

  @override
  String get flipHint => 'Tap the card to see the meaning';

  @override
  String get cardHint => 'Hint';

  @override
  String recallStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recalled $count times in a row',
      one: 'Recalled once in a row',
      zero: 'Not recalled yet',
    );
    return '$_temp0';
  }

  @override
  String get swipeHint => 'Swipe left or right, or use the buttons below';

  @override
  String sessionResult(int known, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total words',
      one: '1 word',
    );
    return 'You remembered $known of $_temp0';
  }

  @override
  String restudyUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed words',
      one: '1 missed word',
    );
    return 'Review $_temp0';
  }

  @override
  String get emptyTopicTitle => 'No words here yet';

  @override
  String get emptyTopicMessage => 'Add a few words to start studying.';

  @override
  String get study => 'Study';

  @override
  String goalNotStarted(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining new words',
      one: '1 new word',
    );
    return 'Let\'s go! Today\'s goal is $_temp0.';
  }

  @override
  String goalInProgress(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining more new words',
      one: '1 more new word',
    );
    return '$_temp0 to reach your goal.';
  }

  @override
  String get welcomeTitle => 'Start your word list';

  @override
  String get welcomeMessage =>
      'Pick a ready-made word pack or add your own words. The app schedules reviews so you remember them.';

  @override
  String get addFirstWord => 'Add first word';

  @override
  String get editTopic => 'Edit topic';

  @override
  String get lookupNotFound =>
      'Not in the dictionary. Please check the spelling.';

  @override
  String get dailyReminder => 'Daily reminder';

  @override
  String get reminderOff => 'Get a notification when it\'s time to review';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderDenied =>
      'Notifications are off. Turn them on for Word Mate in your device settings.';

  @override
  String get reminderFailed => 'Could not set the reminder. Please try again.';

  @override
  String get reminderTitle => 'Time to study';

  @override
  String reminderDue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words are',
      one: '1 word is',
    );
    return '$_temp0 waiting for review.';
  }

  @override
  String get reminderNoDue => 'Add a few new words to keep your streak.';

  @override
  String get yourData => 'Your data';

  @override
  String get exportWords => 'Back up to file';

  @override
  String get exportWordsHint => 'A CSV file with your words and progress';

  @override
  String get importWords => 'Import from file';

  @override
  String get importWordsHint => 'Restore a backup or add a word list';

  @override
  String exportDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Saved $_temp0 to the file.';
  }

  @override
  String get exportEmpty => 'There are no words to back up yet.';

  @override
  String get exportFailed => 'Could not save the file. Please try again.';

  @override
  String importConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Import $_temp0?';
  }

  @override
  String get importConfirmMessage =>
      'Words you already have will not be changed.';

  @override
  String get importAction => 'Import';

  @override
  String importDone(int added) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '$added words',
      one: '1 word',
    );
    return 'Added $_temp0.';
  }

  @override
  String importSkipped(int count) {
    return 'Skipped $count you already have.';
  }

  @override
  String importInvalid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return 'Skipped $_temp0 missing a word or meaning.';
  }

  @override
  String get importFailed =>
      'Could not read the file. Choose a CSV file (UTF-8) with word and meaning columns.';

  @override
  String get importNothing => 'The file has no words to import.';

  @override
  String get startupFailed =>
      'Your study data could not be opened. Try again, or restart your device. Do not uninstall the app, or the data will be lost.';

  @override
  String get failedToLoadData => 'Could not load your data.';

  @override
  String get failedToSaveWord =>
      'Could not save your changes. Please try again.';

  @override
  String get failedToDeleteWord =>
      'Could not delete this word. Please try again.';

  @override
  String continueReview(int count) {
    return 'Keep reviewing ($count left)';
  }

  @override
  String get topicNameTaken => 'You already have a topic with this name.';

  @override
  String get saveAndAddAnother => 'Save and add another';

  @override
  String wordSavedInline(String word, int count) {
    return 'Added “$word”. Total this time: $count';
  }

  @override
  String get exampleHint => 'Example sentence (optional)';

  @override
  String newWordsLater(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new words are',
      one: '1 new word is',
    );
    return '$_temp0 saved for the next days.';
  }

  @override
  String get learnMoreNew => 'Learn more new words';

  @override
  String get dailyGoalHint => 'The most new words you will study each day.';

  @override
  String learnedToday(int count, int goal) {
    return '$count/$goal new words learned';
  }

  @override
  String goalNeedsWords(int remaining) {
    return '$remaining to go. Add new words to keep learning.';
  }

  @override
  String get learnedOfSaved => 'LEARNED / SAVED';

  @override
  String get appearance => 'Style and widgets';

  @override
  String get styleSection => 'Style';

  @override
  String get styleClassic => 'Default';

  @override
  String get styleTerrace => 'Rice terraces';

  @override
  String get styleBay => 'Ha Long Bay';

  @override
  String get styleOldTown => 'Hoi An old town';

  @override
  String get styleRiverNight => 'River lanterns';

  @override
  String get followClock => 'Change with the time of day';

  @override
  String get followClockHint =>
      'Rice terraces in the morning, Ha Long Bay at noon, Hoi An in the afternoon, river lanterns at night';

  @override
  String get followClockOff => 'Style no longer changes with the time of day.';

  @override
  String get homeWidgets => 'Home widgets';

  @override
  String get homeWidgetsHint =>
      'Turn on what you need and drag the handle to reorder.';

  @override
  String get homeWidgetsScene =>
      'The four illustrated styles share this arrangement.';

  @override
  String get homeWidgetsReset => 'Restore default';

  @override
  String get homeEmpty => 'All home widgets are turned off.';

  @override
  String get homeCustomize => 'Choose widgets';

  @override
  String get widgetGreeting => 'Greeting';

  @override
  String get widgetReview => 'Due for review';

  @override
  String get widgetGoal => 'Today\'s goal';

  @override
  String get widgetStats => 'Streak and word count';

  @override
  String get widgetWords => 'Today\'s words';

  @override
  String get widgetTasks => 'Top 3 today';

  @override
  String get widgetProgress => 'This week\'s progress';

  @override
  String get widgetTree => 'Word tree';

  @override
  String get today => 'Today';

  @override
  String get wordsLearnedLabel => 'words learned';

  @override
  String learnedPill(int count, int goal) {
    return '$count of $goal learned';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterTodo => 'To do';

  @override
  String get filterDone => 'Done';

  @override
  String get wordNew => 'New';

  @override
  String get wordDue => 'Due';

  @override
  String get wordDone => 'Done';

  @override
  String moreWords(int count) {
    return 'and $count more';
  }

  @override
  String get noTodoWords => 'You\'ve finished today\'s words.';

  @override
  String get noDoneWords => 'No words studied yet today.';

  @override
  String get noWordsToday => 'No words to study today.';

  @override
  String tasksSummary(int done, int left) {
    return '$done done, $left to go';
  }

  @override
  String get tasksAllDone => 'All 3 done!';

  @override
  String taskReview(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due words',
      one: '1 due word',
    );
    return 'Review $_temp0';
  }

  @override
  String get taskReviewDone => 'Review all due words';

  @override
  String taskLearn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new words',
      one: '1 new word',
    );
    return 'Learn $_temp0';
  }

  @override
  String get taskAdd => 'Add a new word';

  @override
  String get newWordsTodayLabel => 'new words today';

  @override
  String get goalReached => 'Goal reached';

  @override
  String goalLeft(int count) {
    return '$count to go';
  }

  @override
  String treeLevel(int level, int xp, int next) {
    return 'Level $level, $xp XP until level $next';
  }

  @override
  String treeXp(int xp, int total) {
    return '$xp of $total XP';
  }

  @override
  String treeToday(int xp) {
    return '+$xp XP today';
  }

  @override
  String get treeHint => 'Each review earns 10 XP';

  @override
  String streakDays(int count) {
    return '$count-day streak';
  }

  @override
  String get phoneWidgets => 'Phone home screen widgets';

  @override
  String get phoneWidgetsHint =>
      'See your progress and words without opening the app. They follow the style you choose.';

  @override
  String get phoneWidgetToday => 'Today';

  @override
  String get phoneWidgetTodayHint => 'Words learned, words due and your streak';

  @override
  String get phoneWidgetWord => 'Your words';

  @override
  String get phoneWidgetWordHint => 'A new word with its meaning every hour';

  @override
  String get phoneWidgetAddIos =>
      'Touch and hold the home screen, tap Edit, then Add Widget and search for Word Mate.';

  @override
  String get phoneWidgetAddAndroid =>
      'Touch and hold the home screen, tap Widgets and look for Word Mate.';

  @override
  String widgetDue(int count) {
    return '$count to review';
  }

  @override
  String get widgetNothingDue => 'All reviewed';

  @override
  String get wordFieldLabel => 'English word';

  @override
  String get meaningFieldLabel => 'Meaning';

  @override
  String get pickSense => 'Tap the right meaning to set the word type';

  @override
  String get autoDetailsHint => 'Pronunciation and example are added for you';

  @override
  String get wordMissing => 'Enter the English word first.';

  @override
  String get meaningMissing => 'Now add its meaning.';

  @override
  String get meaningSuggestions => 'Suggested meanings';

  @override
  String get dictionarySource =>
      'Dictionary data: Wiktionary, WordNet, CMUdict, Tatoeba. Tap to view licences.';

  @override
  String get widgetPractice => 'Practice';

  @override
  String get practiceExercises => 'Exercises';

  @override
  String get practiceExercisesHint =>
      'Multiple choice, dictation, fill in the blank';

  @override
  String get practiceSentences => 'Write sentences';

  @override
  String get practiceSentencesHint => 'Use new words in sentences of your own';

  @override
  String get practiceTheseWords => 'Do exercises with these words';

  @override
  String get studyModeTitle => 'How do you want to study?';

  @override
  String get studyFlashCards => 'Flashcards';

  @override
  String get studyFlashCardsHint => 'See the word, recall it, flip to check';

  @override
  String get listenSentence => 'Listen to this sentence';

  @override
  String get listenSentenceSlowly => 'Listen to this sentence slowly';

  @override
  String get askIntroduce => 'A new word, take a look';

  @override
  String get askMeaning => 'What does this word mean?';

  @override
  String get askWord => 'Which word has this meaning?';

  @override
  String get askCloze => 'Choose the word that fits';

  @override
  String get askListen => 'Listen and write the word';

  @override
  String get askType => 'Write the English word';

  @override
  String get askArrange => 'Put the words in order';

  @override
  String get answerHint => 'English word...';

  @override
  String startsWithHint(String letter, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letters',
      one: '1 letter',
    );
    return 'Starts with “$letter”, $_temp0';
  }

  @override
  String get checkAnswer => 'Check';

  @override
  String get dontKnow => 'I don\'t remember';

  @override
  String get cannotListen => 'I can\'t listen now';

  @override
  String get answerClose => 'So close! Check your spelling.';

  @override
  String get answerCorrect => 'Correct!';

  @override
  String get answerWrong => 'Not quite. The answer is:';

  @override
  String get continueLabel => 'Continue';

  @override
  String get practiceDone => 'Exercises done!';

  @override
  String practiceResult(int known, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total words',
      one: '1 word',
    );
    return '$known of $_temp0 right';
  }

  @override
  String practiceRetry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed words',
      one: '1 missed word',
    );
    return 'Practise $_temp0 again';
  }

  @override
  String get useTheseWords => 'Write sentences with these words';

  @override
  String get practiceEmpty => 'No words to practise yet';

  @override
  String get practiceEmptyMessage => 'Add a few new words, then come back.';

  @override
  String get writeWithWord => 'Write a sentence with this word';

  @override
  String get sampleSentences => 'Example sentences';

  @override
  String get changeIdea => 'Another idea';

  @override
  String get idea1 => 'Describe something you did recently.';

  @override
  String get idea2 => 'Talk about where you live or work.';

  @override
  String get idea3 => 'Write something you would ask a friend.';

  @override
  String get idea4 => 'Say something you like or dislike.';

  @override
  String get idea5 => 'Describe a plan for this week.';

  @override
  String get idea6 => 'Describe someone you know.';

  @override
  String get sentenceHint => 'Your sentence...';

  @override
  String checkUsesWord(String word) {
    return 'Uses “$word”';
  }

  @override
  String checkLength(int count) {
    return 'At least $count words long';
  }

  @override
  String get checkTidy => 'Capital letter first, punctuation at the end';

  @override
  String checkSpelling(String words) {
    return 'Not in the dictionary: $words. Check the spelling.';
  }

  @override
  String get grammarNote =>
      'The app can\'t check grammar yet. Compare with the examples to correct yourself.';

  @override
  String get saveSentence => 'Save sentence';

  @override
  String get skip => 'Skip this word';

  @override
  String get nextWord => 'Next word';

  @override
  String get finish => 'Done';

  @override
  String get sentenceSaved => 'Your sentence is saved';

  @override
  String sentencesDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sentences',
      one: '1 sentence',
    );
    return 'You wrote $_temp0!';
  }

  @override
  String get sentencesDoneMessage => 'Find them on each word\'s detail page.';

  @override
  String get sentencesNone => 'No sentences this time';

  @override
  String get yourSentences => 'Your sentences';

  @override
  String get noOwnSentences =>
      'You haven\'t written a sentence with this word yet.';

  @override
  String get deleteSentence => 'Delete this sentence';

  @override
  String get sentenceDeleted => 'Sentence deleted';

  @override
  String startupDamaged(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Your study data could not be opened. The file may be damaged. The app has an automatic backup from $time with $_temp0.';
  }

  @override
  String startupMissing(String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Your earlier study data is missing. The app has an automatic backup from $time with $_temp0.';
  }

  @override
  String get restoreBackup => 'Restore this backup';

  @override
  String get restoreFailed => 'Could not restore the backup. Please try again.';

  @override
  String get startFresh => 'Start over';

  @override
  String get startFreshHint =>
      'If you start over, you can still get your old words back in Settings for the next few days.';

  @override
  String get autoBackup => 'Automatic backup';

  @override
  String get autoBackupHint => 'Starts once you have added words';

  @override
  String autoBackupLast(String time) {
    return 'Latest: $time';
  }

  @override
  String get autoBackupNote =>
      'Choose a backup to bring back missing words. These backups stay on this device and are lost if you uninstall the app. Use “Back up to file” to keep a copy.';

  @override
  String autoBackupWords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupFailed =>
      'Could not read this backup. Please choose another one.';
}
