import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi')
  ];

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your English vocab companion ✨'**
  String get registerSubtitle;

  /// No description provided for @avatarFox.
  ///
  /// In en, this message translates to:
  /// **'Fox'**
  String get avatarFox;

  /// No description provided for @avatarOctopus.
  ///
  /// In en, this message translates to:
  /// **'Octopus'**
  String get avatarOctopus;

  /// No description provided for @avatarMoon.
  ///
  /// In en, this message translates to:
  /// **'Moon'**
  String get avatarMoon;

  /// No description provided for @avatarThunder.
  ///
  /// In en, this message translates to:
  /// **'Lightning'**
  String get avatarThunder;

  /// No description provided for @avatarDarts.
  ///
  /// In en, this message translates to:
  /// **'Darts'**
  String get avatarDarts;

  /// No description provided for @avatarBooks.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get avatarBooks;

  /// No description provided for @enterNicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name above to get started.'**
  String get enterNicknameHint;

  /// No description provided for @decreaseGoal.
  ///
  /// In en, this message translates to:
  /// **'Lower goal'**
  String get decreaseGoal;

  /// No description provided for @increaseGoal.
  ///
  /// In en, this message translates to:
  /// **'Raise goal'**
  String get increaseGoal;

  /// No description provided for @changeStyle.
  ///
  /// In en, this message translates to:
  /// **'Change style'**
  String get changeStyle;

  /// No description provided for @taskReviewLater.
  ///
  /// In en, this message translates to:
  /// **'Review words when they are due'**
  String get taskReviewLater;

  /// No description provided for @wordPacks.
  ///
  /// In en, this message translates to:
  /// **'Ready-made word packs'**
  String get wordPacks;

  /// No description provided for @wordPacksHint.
  ///
  /// In en, this message translates to:
  /// **'200 common words with example sentences'**
  String get wordPacksHint;

  /// No description provided for @choosePack.
  ///
  /// In en, this message translates to:
  /// **'Choose a word pack'**
  String get choosePack;

  /// No description provided for @viewPack.
  ///
  /// In en, this message translates to:
  /// **'View the word pack'**
  String get viewPack;

  /// No description provided for @packProgress.
  ///
  /// In en, this message translates to:
  /// **'{saved}/{count} words added'**
  String packProgress(int saved, int count);

  /// No description provided for @packNote.
  ///
  /// In en, this message translates to:
  /// **'You get only a few new words a day, based on your goal, so it never piles up.'**
  String get packNote;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get deselectAll;

  /// No description provided for @selectedWords.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedWords(int count);

  /// No description provided for @addPackWords.
  ///
  /// In en, this message translates to:
  /// **'Add {count, plural, =1{1 word} other{{count} words}}'**
  String addPackWords(int count);

  /// No description provided for @alreadySaved.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get alreadySaved;

  /// No description provided for @packComplete.
  ///
  /// In en, this message translates to:
  /// **'You have every word in this pack'**
  String get packComplete;

  /// No description provided for @packAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {count, plural, =1{1 word} other{{count} words}} to {topic}.'**
  String packAdded(int count, String topic);

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Choose your avatar'**
  String get chooseAvatar;

  /// No description provided for @whatShouldWeCallYou.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get whatShouldWeCallYou;

  /// No description provided for @nicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Your nickname...'**
  String get nicknameHint;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @letsGo.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go'**
  String get letsGo;

  /// No description provided for @setDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Set your daily goal 🎯'**
  String get setDailyGoal;

  /// No description provided for @howManyWords.
  ///
  /// In en, this message translates to:
  /// **'How many words will you learn each day?'**
  String get howManyWords;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting...'**
  String get starting;

  /// No description provided for @startLearning.
  ///
  /// In en, this message translates to:
  /// **'Start Learning'**
  String get startLearning;

  /// No description provided for @wordsPerDay.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{word per day} other{words per day}}'**
  String wordsPerDay(int count);

  /// No description provided for @wordsPerMonth.
  ///
  /// In en, this message translates to:
  /// **'📅 That\'s ~{count} words a month!'**
  String wordsPerMonth(int count);

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get goodEvening;

  /// No description provided for @todaysGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Goal'**
  String get todaysGoal;

  /// No description provided for @goalCrushed.
  ///
  /// In en, this message translates to:
  /// **'You\'ve crushed your goal! 🎉'**
  String get goalCrushed;

  /// No description provided for @almostThere.
  ///
  /// In en, this message translates to:
  /// **'Almost there! Just {remaining, plural, =1{1 more new word} other{{remaining} more new words}}.'**
  String almostThere(int remaining);

  /// No description provided for @dayStreak.
  ///
  /// In en, this message translates to:
  /// **'DAY STREAK'**
  String get dayStreak;

  /// No description provided for @wordsSaved.
  ///
  /// In en, this message translates to:
  /// **'WORDS SAVED'**
  String get wordsSaved;

  /// No description provided for @dueForReview.
  ///
  /// In en, this message translates to:
  /// **'Due for Review'**
  String get dueForReview;

  /// No description provided for @wordsPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}} pending'**
  String wordsPending(int count);

  /// No description provided for @noWordsDue.
  ///
  /// In en, this message translates to:
  /// **'No words due! 🎉'**
  String get noWordsDue;

  /// No description provided for @startReview.
  ///
  /// In en, this message translates to:
  /// **'Start Review'**
  String get startReview;

  /// No description provided for @popularTopics.
  ///
  /// In en, this message translates to:
  /// **'Popular Topics'**
  String get popularTopics;

  /// No description provided for @searchTopics.
  ///
  /// In en, this message translates to:
  /// **'Search topics...'**
  String get searchTopics;

  /// No description provided for @failedToLoadTopics.
  ///
  /// In en, this message translates to:
  /// **'Failed to load topics'**
  String get failedToLoadTopics;

  /// No description provided for @deleteTopic.
  ///
  /// In en, this message translates to:
  /// **'Delete Topic'**
  String get deleteTopic;

  /// No description provided for @deleteTopicConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{topicName}\"? The words in this topic will not be deleted.'**
  String deleteTopicConfirm(String topicName);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @newTopic.
  ///
  /// In en, this message translates to:
  /// **'New Topic'**
  String get newTopic;

  /// No description provided for @topicName.
  ///
  /// In en, this message translates to:
  /// **'Topic Name'**
  String get topicName;

  /// No description provided for @topicNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Academic, Travel...'**
  String get topicNameHint;

  /// No description provided for @chooseThemeColor.
  ///
  /// In en, this message translates to:
  /// **'Choose a theme color'**
  String get chooseThemeColor;

  /// No description provided for @createTopic.
  ///
  /// In en, this message translates to:
  /// **'Create Topic'**
  String get createTopic;

  /// No description provided for @wordsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String wordsCount(int count);

  /// No description provided for @searchWord.
  ///
  /// In en, this message translates to:
  /// **'Search word...'**
  String get searchWord;

  /// No description provided for @failedToLoadVocab.
  ///
  /// In en, this message translates to:
  /// **'Failed to load vocabulary list.'**
  String get failedToLoadVocab;

  /// No description provided for @noWordsFound.
  ///
  /// In en, this message translates to:
  /// **'No words found.'**
  String get noWordsFound;

  /// No description provided for @cannotPlayAudio.
  ///
  /// In en, this message translates to:
  /// **'Cannot play audio! 🔊'**
  String get cannotPlayAudio;

  /// No description provided for @timeSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 second} other{{count} seconds}}'**
  String timeSeconds(int count);

  /// No description provided for @timeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String timeMinutes(int count);

  /// No description provided for @timeHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String timeHours(int count);

  /// No description provided for @timeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String timeDays(int count);

  /// No description provided for @timeMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String timeMonths(int count);

  /// No description provided for @timeYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year} other{{count} years}}'**
  String timeYears(int count);

  /// No description provided for @learning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get learning;

  /// No description provided for @mastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get mastered;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'You have completed!'**
  String get completed;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go Back'**
  String get goBack;

  /// No description provided for @failedToLoadCards.
  ///
  /// In en, this message translates to:
  /// **'Failed to load cards.'**
  String get failedToLoadCards;

  /// No description provided for @newWord.
  ///
  /// In en, this message translates to:
  /// **'New Word ✨'**
  String get newWord;

  /// No description provided for @enterWord.
  ///
  /// In en, this message translates to:
  /// **'Enter word...'**
  String get enterWord;

  /// No description provided for @meaningHint.
  ///
  /// In en, this message translates to:
  /// **'Enter meaning...'**
  String get meaningHint;

  /// No description provided for @wordAdded.
  ///
  /// In en, this message translates to:
  /// **'Word added successfully! ✨'**
  String get wordAdded;

  /// No description provided for @failedToAddWord.
  ///
  /// In en, this message translates to:
  /// **'Failed to add word. Please try again.'**
  String get failedToAddWord;

  /// No description provided for @wordAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'This word is already in your list.'**
  String get wordAlreadyExists;

  /// No description provided for @wordType.
  ///
  /// In en, this message translates to:
  /// **'Word Type'**
  String get wordType;

  /// No description provided for @topics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get topics;

  /// No description provided for @chooseTopic.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get chooseTopic;

  /// No description provided for @topicNameHint2.
  ///
  /// In en, this message translates to:
  /// **'Topic name...'**
  String get topicNameHint2;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addToWordy.
  ///
  /// In en, this message translates to:
  /// **'Add word ✨'**
  String get addToWordy;

  /// No description provided for @addTopic.
  ///
  /// In en, this message translates to:
  /// **'Add Topic'**
  String get addTopic;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @defaultNickname.
  ///
  /// In en, this message translates to:
  /// **'Learner'**
  String get defaultNickname;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get vietnamese;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @wordDetail.
  ///
  /// In en, this message translates to:
  /// **'Word Detail'**
  String get wordDetail;

  /// No description provided for @example.
  ///
  /// In en, this message translates to:
  /// **'EXAMPLE'**
  String get example;

  /// No description provided for @reviewStreak.
  ///
  /// In en, this message translates to:
  /// **'REVIEW STREAK'**
  String get reviewStreak;

  /// No description provided for @memoryLevel.
  ///
  /// In en, this message translates to:
  /// **'MEMORY LEVEL'**
  String get memoryLevel;

  /// No description provided for @nextInDays.
  ///
  /// In en, this message translates to:
  /// **'Next: in {days, plural, =1{1 day} other{{days} days}}'**
  String nextInDays(int days);

  /// No description provided for @nextToday.
  ///
  /// In en, this message translates to:
  /// **'Next: Today'**
  String get nextToday;

  /// No description provided for @nextTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Next: Tomorrow'**
  String get nextTomorrow;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @confirmDelete.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDelete;

  /// No description provided for @deleteWordConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this word?'**
  String get deleteWordConfirm;

  /// No description provided for @wordDeleted.
  ///
  /// In en, this message translates to:
  /// **'Word deleted successfully'**
  String get wordDeleted;

  /// No description provided for @otherTopic.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get otherTopic;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @wordMateLearner.
  ///
  /// In en, this message translates to:
  /// **'Word Mate Learner'**
  String get wordMateLearner;

  /// No description provided for @targetWordsPerDay.
  ///
  /// In en, this message translates to:
  /// **'Target words/day'**
  String get targetWordsPerDay;

  /// No description provided for @noExample.
  ///
  /// In en, this message translates to:
  /// **'No example'**
  String get noExample;

  /// No description provided for @weeklyActivity.
  ///
  /// In en, this message translates to:
  /// **'Weekly Activity'**
  String get weeklyActivity;

  /// No description provided for @reviewsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewsCount(int count);

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get accuracy;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due Today'**
  String get dueToday;

  /// No description provided for @daysInARow.
  ///
  /// In en, this message translates to:
  /// **'days in a row'**
  String get daysInARow;

  /// No description provided for @totalVocabulary.
  ///
  /// In en, this message translates to:
  /// **'total vocabulary'**
  String get totalVocabulary;

  /// No description provided for @retentionSolid.
  ///
  /// In en, this message translates to:
  /// **'well remembered'**
  String get retentionSolid;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'in progress'**
  String get inProgress;

  /// No description provided for @typeNoun.
  ///
  /// In en, this message translates to:
  /// **'Noun'**
  String get typeNoun;

  /// No description provided for @typeVerb.
  ///
  /// In en, this message translates to:
  /// **'Verb'**
  String get typeVerb;

  /// No description provided for @typeAdj.
  ///
  /// In en, this message translates to:
  /// **'Adj'**
  String get typeAdj;

  /// No description provided for @typeAdv.
  ///
  /// In en, this message translates to:
  /// **'Adv'**
  String get typeAdv;

  /// No description provided for @typeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get typeOther;

  /// No description provided for @topicCommunication.
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get topicCommunication;

  /// No description provided for @topicDailyLife.
  ///
  /// In en, this message translates to:
  /// **'Daily Life'**
  String get topicDailyLife;

  /// No description provided for @topicWork.
  ///
  /// In en, this message translates to:
  /// **'Work & Career'**
  String get topicWork;

  /// No description provided for @topicTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get topicTravel;

  /// No description provided for @topicAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic & IELTS'**
  String get topicAcademic;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @editWord.
  ///
  /// In en, this message translates to:
  /// **'Edit word'**
  String get editWord;

  /// No description provided for @wordUpdated.
  ///
  /// In en, this message translates to:
  /// **'Changes saved! ✨'**
  String get wordUpdated;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @listenSlowly.
  ///
  /// In en, this message translates to:
  /// **'Listen slowly'**
  String get listenSlowly;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @notRemembered.
  ///
  /// In en, this message translates to:
  /// **'Don\'t know'**
  String get notRemembered;

  /// No description provided for @remembered.
  ///
  /// In en, this message translates to:
  /// **'Know it'**
  String get remembered;

  /// No description provided for @flipHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the card to see the meaning'**
  String get flipHint;

  /// No description provided for @cardHint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get cardHint;

  /// No description provided for @recallStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Not recalled yet} =1{Recalled once in a row} other{Recalled {count} times in a row}}'**
  String recallStreak(int count);

  /// No description provided for @swipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe left or right, or use the buttons below'**
  String get swipeHint;

  /// No description provided for @sessionResult.
  ///
  /// In en, this message translates to:
  /// **'You remembered {known} of {total, plural, =1{1 word} other{{total} words}}'**
  String sessionResult(int known, int total);

  /// No description provided for @restudyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Review {count, plural, =1{1 missed word} other{{count} missed words}}'**
  String restudyUnknown(int count);

  /// No description provided for @emptyTopicTitle.
  ///
  /// In en, this message translates to:
  /// **'No words here yet'**
  String get emptyTopicTitle;

  /// No description provided for @emptyTopicMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a few words to start studying.'**
  String get emptyTopicMessage;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @goalNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go! Today\'s goal is {remaining, plural, =1{1 new word} other{{remaining} new words}}.'**
  String goalNotStarted(int remaining);

  /// No description provided for @goalInProgress.
  ///
  /// In en, this message translates to:
  /// **'{remaining, plural, =1{1 more new word} other{{remaining} more new words}} to reach your goal.'**
  String goalInProgress(int remaining);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Start your word list'**
  String get welcomeTitle;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a ready-made word pack or add your own words. The app schedules reviews so you remember them.'**
  String get welcomeMessage;

  /// No description provided for @addFirstWord.
  ///
  /// In en, this message translates to:
  /// **'Add first word'**
  String get addFirstWord;

  /// No description provided for @editTopic.
  ///
  /// In en, this message translates to:
  /// **'Edit topic'**
  String get editTopic;

  /// No description provided for @lookupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not in the dictionary. Please check the spelling.'**
  String get lookupNotFound;

  /// No description provided for @dailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get dailyReminder;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Get a notification when it\'s time to review'**
  String get reminderOff;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @reminderDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. Turn them on for Word Mate in your device settings.'**
  String get reminderDenied;

  /// No description provided for @reminderFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not set the reminder. Please try again.'**
  String get reminderFailed;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to study'**
  String get reminderTitle;

  /// No description provided for @reminderDue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word is} other{{count} words are}} waiting for review.'**
  String reminderDue(int count);

  /// No description provided for @reminderNoDue.
  ///
  /// In en, this message translates to:
  /// **'Add a few new words to keep your streak.'**
  String get reminderNoDue;

  /// No description provided for @yourData.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get yourData;

  /// No description provided for @exportWords.
  ///
  /// In en, this message translates to:
  /// **'Back up to file'**
  String get exportWords;

  /// No description provided for @exportWordsHint.
  ///
  /// In en, this message translates to:
  /// **'A CSV file with your words and progress'**
  String get exportWordsHint;

  /// No description provided for @importWords.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get importWords;

  /// No description provided for @importWordsHint.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup or add a word list'**
  String get importWordsHint;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Saved {count, plural, =1{1 word} other{{count} words}} to the file.'**
  String exportDone(int count);

  /// No description provided for @exportEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no words to back up yet.'**
  String get exportEmpty;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file. Please try again.'**
  String get exportFailed;

  /// No description provided for @importConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Import {count, plural, =1{1 word} other{{count} words}}?'**
  String importConfirmTitle(int count);

  /// No description provided for @importConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Words you already have will not be changed.'**
  String get importConfirmMessage;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Added {added, plural, =1{1 word} other{{added} words}}.'**
  String importDone(int added);

  /// No description provided for @importSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped {count} you already have.'**
  String importSkipped(int count);

  /// No description provided for @importInvalid.
  ///
  /// In en, this message translates to:
  /// **'Skipped {count, plural, =1{1 row} other{{count} rows}} missing a word or meaning.'**
  String importInvalid(int count);

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file. Choose a CSV file (UTF-8) with word and meaning columns.'**
  String get importFailed;

  /// No description provided for @importNothing.
  ///
  /// In en, this message translates to:
  /// **'The file has no words to import.'**
  String get importNothing;

  /// No description provided for @startupFailed.
  ///
  /// In en, this message translates to:
  /// **'Your study data could not be opened. Try again, or restart your device. Do not uninstall the app, or the data will be lost.'**
  String get startupFailed;

  /// No description provided for @failedToLoadData.
  ///
  /// In en, this message translates to:
  /// **'Could not load your data.'**
  String get failedToLoadData;

  /// No description provided for @failedToSaveWord.
  ///
  /// In en, this message translates to:
  /// **'Could not save your changes. Please try again.'**
  String get failedToSaveWord;

  /// No description provided for @failedToDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'Could not delete this word. Please try again.'**
  String get failedToDeleteWord;

  /// No description provided for @continueReview.
  ///
  /// In en, this message translates to:
  /// **'Keep reviewing ({count} left)'**
  String continueReview(int count);

  /// No description provided for @topicNameTaken.
  ///
  /// In en, this message translates to:
  /// **'You already have a topic with this name.'**
  String get topicNameTaken;

  /// No description provided for @saveAndAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Save and add another'**
  String get saveAndAddAnother;

  /// No description provided for @wordSavedInline.
  ///
  /// In en, this message translates to:
  /// **'Added “{word}”. Total this time: {count}'**
  String wordSavedInline(String word, int count);

  /// No description provided for @exampleHint.
  ///
  /// In en, this message translates to:
  /// **'Example sentence (optional)'**
  String get exampleHint;

  /// No description provided for @newWordsLater.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new word is} other{{count} new words are}} saved for the next days.'**
  String newWordsLater(int count);

  /// No description provided for @learnMoreNew.
  ///
  /// In en, this message translates to:
  /// **'Learn more new words'**
  String get learnMoreNew;

  /// No description provided for @dailyGoalHint.
  ///
  /// In en, this message translates to:
  /// **'The most new words you will study each day.'**
  String get dailyGoalHint;

  /// No description provided for @learnedToday.
  ///
  /// In en, this message translates to:
  /// **'{count}/{goal} new words learned'**
  String learnedToday(int count, int goal);

  /// No description provided for @goalNeedsWords.
  ///
  /// In en, this message translates to:
  /// **'{remaining} to go. Add new words to keep learning.'**
  String goalNeedsWords(int remaining);

  /// No description provided for @learnedOfSaved.
  ///
  /// In en, this message translates to:
  /// **'LEARNED / SAVED'**
  String get learnedOfSaved;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Style and widgets'**
  String get appearance;

  /// No description provided for @styleSection.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get styleSection;

  /// No description provided for @styleClassic.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get styleClassic;

  /// No description provided for @styleTerrace.
  ///
  /// In en, this message translates to:
  /// **'Rice terraces'**
  String get styleTerrace;

  /// No description provided for @styleBay.
  ///
  /// In en, this message translates to:
  /// **'Ha Long Bay'**
  String get styleBay;

  /// No description provided for @styleOldTown.
  ///
  /// In en, this message translates to:
  /// **'Hoi An old town'**
  String get styleOldTown;

  /// No description provided for @styleRiverNight.
  ///
  /// In en, this message translates to:
  /// **'River lanterns'**
  String get styleRiverNight;

  /// No description provided for @followClock.
  ///
  /// In en, this message translates to:
  /// **'Change with the time of day'**
  String get followClock;

  /// No description provided for @followClockHint.
  ///
  /// In en, this message translates to:
  /// **'Rice terraces in the morning, Ha Long Bay at noon, Hoi An in the afternoon, river lanterns at night'**
  String get followClockHint;

  /// No description provided for @followClockOff.
  ///
  /// In en, this message translates to:
  /// **'Style no longer changes with the time of day.'**
  String get followClockOff;

  /// No description provided for @homeWidgets.
  ///
  /// In en, this message translates to:
  /// **'Home widgets'**
  String get homeWidgets;

  /// No description provided for @homeWidgetsHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on what you need and drag the handle to reorder.'**
  String get homeWidgetsHint;

  /// No description provided for @homeWidgetsScene.
  ///
  /// In en, this message translates to:
  /// **'The four illustrated styles share this arrangement.'**
  String get homeWidgetsScene;

  /// No description provided for @homeWidgetsReset.
  ///
  /// In en, this message translates to:
  /// **'Restore default'**
  String get homeWidgetsReset;

  /// No description provided for @homeEmpty.
  ///
  /// In en, this message translates to:
  /// **'All home widgets are turned off.'**
  String get homeEmpty;

  /// No description provided for @homeCustomize.
  ///
  /// In en, this message translates to:
  /// **'Choose widgets'**
  String get homeCustomize;

  /// No description provided for @widgetGreeting.
  ///
  /// In en, this message translates to:
  /// **'Greeting'**
  String get widgetGreeting;

  /// No description provided for @widgetReview.
  ///
  /// In en, this message translates to:
  /// **'Due for review'**
  String get widgetReview;

  /// No description provided for @widgetGoal.
  ///
  /// In en, this message translates to:
  /// **'Today\'s goal'**
  String get widgetGoal;

  /// No description provided for @widgetStats.
  ///
  /// In en, this message translates to:
  /// **'Streak and word count'**
  String get widgetStats;

  /// No description provided for @widgetWords.
  ///
  /// In en, this message translates to:
  /// **'Today\'s words'**
  String get widgetWords;

  /// No description provided for @widgetTasks.
  ///
  /// In en, this message translates to:
  /// **'Top 3 today'**
  String get widgetTasks;

  /// No description provided for @widgetProgress.
  ///
  /// In en, this message translates to:
  /// **'This week\'s progress'**
  String get widgetProgress;

  /// No description provided for @widgetTree.
  ///
  /// In en, this message translates to:
  /// **'Word tree'**
  String get widgetTree;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @wordsLearnedLabel.
  ///
  /// In en, this message translates to:
  /// **'words learned'**
  String get wordsLearnedLabel;

  /// No description provided for @learnedPill.
  ///
  /// In en, this message translates to:
  /// **'{count} of {goal} learned'**
  String learnedPill(int count, int goal);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterTodo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get filterTodo;

  /// No description provided for @filterDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// No description provided for @wordNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get wordNew;

  /// No description provided for @wordDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get wordDue;

  /// No description provided for @wordDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wordDone;

  /// No description provided for @moreWords.
  ///
  /// In en, this message translates to:
  /// **'and {count} more'**
  String moreWords(int count);

  /// No description provided for @noTodoWords.
  ///
  /// In en, this message translates to:
  /// **'You\'ve finished today\'s words.'**
  String get noTodoWords;

  /// No description provided for @noDoneWords.
  ///
  /// In en, this message translates to:
  /// **'No words studied yet today.'**
  String get noDoneWords;

  /// No description provided for @noWordsToday.
  ///
  /// In en, this message translates to:
  /// **'No words to study today.'**
  String get noWordsToday;

  /// No description provided for @tasksSummary.
  ///
  /// In en, this message translates to:
  /// **'{done} done, {left} to go'**
  String tasksSummary(int done, int left);

  /// No description provided for @tasksAllDone.
  ///
  /// In en, this message translates to:
  /// **'All 3 done!'**
  String get tasksAllDone;

  /// No description provided for @taskReview.
  ///
  /// In en, this message translates to:
  /// **'Review {count, plural, =1{1 due word} other{{count} due words}}'**
  String taskReview(int count);

  /// No description provided for @taskReviewDone.
  ///
  /// In en, this message translates to:
  /// **'Review all due words'**
  String get taskReviewDone;

  /// No description provided for @taskLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn {count, plural, =1{1 new word} other{{count} new words}}'**
  String taskLearn(int count);

  /// No description provided for @taskAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a new word'**
  String get taskAdd;

  /// No description provided for @newWordsTodayLabel.
  ///
  /// In en, this message translates to:
  /// **'new words today'**
  String get newWordsTodayLabel;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalReached;

  /// No description provided for @goalLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} to go'**
  String goalLeft(int count);

  /// No description provided for @treeLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {level}, {xp} XP until level {next}'**
  String treeLevel(int level, int xp, int next);

  /// No description provided for @treeXp.
  ///
  /// In en, this message translates to:
  /// **'{xp} of {total} XP'**
  String treeXp(int xp, int total);

  /// No description provided for @treeToday.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP today'**
  String treeToday(int xp);

  /// No description provided for @treeHint.
  ///
  /// In en, this message translates to:
  /// **'Each review earns 10 XP'**
  String get treeHint;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String streakDays(int count);

  /// No description provided for @phoneWidgets.
  ///
  /// In en, this message translates to:
  /// **'Phone home screen widgets'**
  String get phoneWidgets;

  /// No description provided for @phoneWidgetsHint.
  ///
  /// In en, this message translates to:
  /// **'See your progress and words without opening the app. They follow the style you choose.'**
  String get phoneWidgetsHint;

  /// No description provided for @phoneWidgetToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get phoneWidgetToday;

  /// No description provided for @phoneWidgetTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Words learned, words due and your streak'**
  String get phoneWidgetTodayHint;

  /// No description provided for @phoneWidgetWord.
  ///
  /// In en, this message translates to:
  /// **'Your words'**
  String get phoneWidgetWord;

  /// No description provided for @phoneWidgetWordHint.
  ///
  /// In en, this message translates to:
  /// **'A new word with its meaning every hour'**
  String get phoneWidgetWordHint;

  /// No description provided for @phoneWidgetAddIos.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the home screen, tap Edit, then Add Widget and search for Word Mate.'**
  String get phoneWidgetAddIos;

  /// No description provided for @phoneWidgetAddAndroid.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the home screen, tap Widgets and look for Word Mate.'**
  String get phoneWidgetAddAndroid;

  /// No description provided for @widgetDue.
  ///
  /// In en, this message translates to:
  /// **'{count} to review'**
  String widgetDue(int count);

  /// No description provided for @widgetNothingDue.
  ///
  /// In en, this message translates to:
  /// **'All reviewed'**
  String get widgetNothingDue;

  /// No description provided for @wordFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'English word'**
  String get wordFieldLabel;

  /// No description provided for @meaningFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaningFieldLabel;

  /// No description provided for @pickSense.
  ///
  /// In en, this message translates to:
  /// **'Tap the right meaning to set the word type'**
  String get pickSense;

  /// No description provided for @autoDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation and example are added for you'**
  String get autoDetailsHint;

  /// No description provided for @wordMissing.
  ///
  /// In en, this message translates to:
  /// **'Enter the English word first.'**
  String get wordMissing;

  /// No description provided for @meaningMissing.
  ///
  /// In en, this message translates to:
  /// **'Now add its meaning.'**
  String get meaningMissing;

  /// No description provided for @meaningSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggested meanings'**
  String get meaningSuggestions;

  /// No description provided for @dictionarySource.
  ///
  /// In en, this message translates to:
  /// **'Dictionary data: Wiktionary, WordNet, CMUdict, Tatoeba. Tap to view licences.'**
  String get dictionarySource;

  /// No description provided for @widgetPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get widgetPractice;

  /// No description provided for @practiceExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get practiceExercises;

  /// No description provided for @practiceExercisesHint.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice, dictation, fill in the blank'**
  String get practiceExercisesHint;

  /// No description provided for @practiceSentences.
  ///
  /// In en, this message translates to:
  /// **'Write sentences'**
  String get practiceSentences;

  /// No description provided for @practiceSentencesHint.
  ///
  /// In en, this message translates to:
  /// **'Use new words in sentences of your own'**
  String get practiceSentencesHint;

  /// No description provided for @practiceTheseWords.
  ///
  /// In en, this message translates to:
  /// **'Do exercises with these words'**
  String get practiceTheseWords;

  /// No description provided for @studyModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to study?'**
  String get studyModeTitle;

  /// No description provided for @studyFlashCards.
  ///
  /// In en, this message translates to:
  /// **'Flashcards'**
  String get studyFlashCards;

  /// No description provided for @studyFlashCardsHint.
  ///
  /// In en, this message translates to:
  /// **'See the word, recall it, flip to check'**
  String get studyFlashCardsHint;

  /// No description provided for @listenSentence.
  ///
  /// In en, this message translates to:
  /// **'Listen to this sentence'**
  String get listenSentence;

  /// No description provided for @listenSentenceSlowly.
  ///
  /// In en, this message translates to:
  /// **'Listen to this sentence slowly'**
  String get listenSentenceSlowly;

  /// No description provided for @askIntroduce.
  ///
  /// In en, this message translates to:
  /// **'A new word, take a look'**
  String get askIntroduce;

  /// No description provided for @askMeaning.
  ///
  /// In en, this message translates to:
  /// **'What does this word mean?'**
  String get askMeaning;

  /// No description provided for @askWord.
  ///
  /// In en, this message translates to:
  /// **'Which word has this meaning?'**
  String get askWord;

  /// No description provided for @askCloze.
  ///
  /// In en, this message translates to:
  /// **'Choose the word that fits'**
  String get askCloze;

  /// No description provided for @askListen.
  ///
  /// In en, this message translates to:
  /// **'Listen and write the word'**
  String get askListen;

  /// No description provided for @askType.
  ///
  /// In en, this message translates to:
  /// **'Write the English word'**
  String get askType;

  /// No description provided for @askArrange.
  ///
  /// In en, this message translates to:
  /// **'Put the words in order'**
  String get askArrange;

  /// No description provided for @answerHint.
  ///
  /// In en, this message translates to:
  /// **'English word...'**
  String get answerHint;

  /// No description provided for @startsWithHint.
  ///
  /// In en, this message translates to:
  /// **'Starts with “{letter}”, {count, plural, =1{1 letter} other{{count} letters}}'**
  String startsWithHint(String letter, int count);

  /// No description provided for @checkAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get checkAnswer;

  /// No description provided for @dontKnow.
  ///
  /// In en, this message translates to:
  /// **'I don\'t remember'**
  String get dontKnow;

  /// No description provided for @cannotListen.
  ///
  /// In en, this message translates to:
  /// **'I can\'t listen now'**
  String get cannotListen;

  /// No description provided for @answerClose.
  ///
  /// In en, this message translates to:
  /// **'So close! Check your spelling.'**
  String get answerClose;

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get answerCorrect;

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. The answer is:'**
  String get answerWrong;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @practiceDone.
  ///
  /// In en, this message translates to:
  /// **'Exercises done!'**
  String get practiceDone;

  /// No description provided for @practiceResult.
  ///
  /// In en, this message translates to:
  /// **'{known} of {total, plural, =1{1 word} other{{total} words}} right'**
  String practiceResult(int known, int total);

  /// No description provided for @practiceRetry.
  ///
  /// In en, this message translates to:
  /// **'Practise {count, plural, =1{1 missed word} other{{count} missed words}} again'**
  String practiceRetry(int count);

  /// No description provided for @useTheseWords.
  ///
  /// In en, this message translates to:
  /// **'Write sentences with these words'**
  String get useTheseWords;

  /// No description provided for @practiceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No words to practise yet'**
  String get practiceEmpty;

  /// No description provided for @practiceEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a few new words, then come back.'**
  String get practiceEmptyMessage;

  /// No description provided for @writeWithWord.
  ///
  /// In en, this message translates to:
  /// **'Write a sentence with this word'**
  String get writeWithWord;

  /// No description provided for @sampleSentences.
  ///
  /// In en, this message translates to:
  /// **'Example sentences'**
  String get sampleSentences;

  /// No description provided for @changeIdea.
  ///
  /// In en, this message translates to:
  /// **'Another idea'**
  String get changeIdea;

  /// No description provided for @idea1.
  ///
  /// In en, this message translates to:
  /// **'Describe something you did recently.'**
  String get idea1;

  /// No description provided for @idea2.
  ///
  /// In en, this message translates to:
  /// **'Talk about where you live or work.'**
  String get idea2;

  /// No description provided for @idea3.
  ///
  /// In en, this message translates to:
  /// **'Write something you would ask a friend.'**
  String get idea3;

  /// No description provided for @idea4.
  ///
  /// In en, this message translates to:
  /// **'Say something you like or dislike.'**
  String get idea4;

  /// No description provided for @idea5.
  ///
  /// In en, this message translates to:
  /// **'Describe a plan for this week.'**
  String get idea5;

  /// No description provided for @idea6.
  ///
  /// In en, this message translates to:
  /// **'Describe someone you know.'**
  String get idea6;

  /// No description provided for @sentenceHint.
  ///
  /// In en, this message translates to:
  /// **'Your sentence...'**
  String get sentenceHint;

  /// No description provided for @checkUsesWord.
  ///
  /// In en, this message translates to:
  /// **'Uses “{word}”'**
  String checkUsesWord(String word);

  /// No description provided for @checkLength.
  ///
  /// In en, this message translates to:
  /// **'At least {count} words long'**
  String checkLength(int count);

  /// No description provided for @checkTidy.
  ///
  /// In en, this message translates to:
  /// **'Capital letter first, punctuation at the end'**
  String get checkTidy;

  /// No description provided for @checkSpelling.
  ///
  /// In en, this message translates to:
  /// **'Not in the dictionary: {words}. Check the spelling.'**
  String checkSpelling(String words);

  /// No description provided for @grammarNote.
  ///
  /// In en, this message translates to:
  /// **'The app can\'t check grammar yet. Compare with the examples to correct yourself.'**
  String get grammarNote;

  /// No description provided for @saveSentence.
  ///
  /// In en, this message translates to:
  /// **'Save sentence'**
  String get saveSentence;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip this word'**
  String get skip;

  /// No description provided for @nextWord.
  ///
  /// In en, this message translates to:
  /// **'Next word'**
  String get nextWord;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get finish;

  /// No description provided for @sentenceSaved.
  ///
  /// In en, this message translates to:
  /// **'Your sentence is saved'**
  String get sentenceSaved;

  /// No description provided for @sentencesDone.
  ///
  /// In en, this message translates to:
  /// **'You wrote {count, plural, =1{1 sentence} other{{count} sentences}}!'**
  String sentencesDone(int count);

  /// No description provided for @sentencesDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Find them on each word\'s detail page.'**
  String get sentencesDoneMessage;

  /// No description provided for @sentencesNone.
  ///
  /// In en, this message translates to:
  /// **'No sentences this time'**
  String get sentencesNone;

  /// No description provided for @yourSentences.
  ///
  /// In en, this message translates to:
  /// **'Your sentences'**
  String get yourSentences;

  /// No description provided for @noOwnSentences.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t written a sentence with this word yet.'**
  String get noOwnSentences;

  /// No description provided for @deleteSentence.
  ///
  /// In en, this message translates to:
  /// **'Delete this sentence'**
  String get deleteSentence;

  /// No description provided for @sentenceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Sentence deleted'**
  String get sentenceDeleted;

  /// No description provided for @startupDamaged.
  ///
  /// In en, this message translates to:
  /// **'Your study data could not be opened. The file may be damaged. The app has an automatic backup from {time} with {count, plural, =1{1 word} other{{count} words}}.'**
  String startupDamaged(String time, int count);

  /// No description provided for @startupMissing.
  ///
  /// In en, this message translates to:
  /// **'Your earlier study data is missing. The app has an automatic backup from {time} with {count, plural, =1{1 word} other{{count} words}}.'**
  String startupMissing(String time, int count);

  /// No description provided for @restoreBackup.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup'**
  String get restoreBackup;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the backup. Please try again.'**
  String get restoreFailed;

  /// No description provided for @startFresh.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startFresh;

  /// No description provided for @startFreshHint.
  ///
  /// In en, this message translates to:
  /// **'If you start over, you can still get your old words back in Settings for the next few days.'**
  String get startFreshHint;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get autoBackup;

  /// No description provided for @autoBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Starts once you have added words'**
  String get autoBackupHint;

  /// No description provided for @autoBackupLast.
  ///
  /// In en, this message translates to:
  /// **'Latest: {time}'**
  String autoBackupLast(String time);

  /// No description provided for @autoBackupNote.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup to bring back missing words. These backups stay on this device and are lost if you uninstall the app. Use “Back up to file” to keep a copy.'**
  String get autoBackupNote;

  /// No description provided for @autoBackupWords.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 word} other{{count} words}}'**
  String autoBackupWords(int count);

  /// No description provided for @autoBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read this backup. Please choose another one.'**
  String get autoBackupFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
