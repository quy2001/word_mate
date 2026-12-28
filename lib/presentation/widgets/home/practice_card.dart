import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:word_mate/l10n/app_localizations.dart';
import 'package:word_mate/presentation/widgets/home/home_card.dart';
import 'package:word_mate/presentation/widgets/session/study_mode_tile.dart';

/// Lối vào bài tập và phần đặt câu.
class PracticeCard extends StatelessWidget {
  final VoidCallback onExercises;
  final VoidCallback onSentences;

  const PracticeCard({super.key, required this.onExercises, required this.onSentences});

  @override
  Widget build(BuildContext context) => HomeCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppLocalizations.of(context)!.widgetPractice, style: HomeCard.titleStyle(context)),
            SizedBox(height: 14.h),
            StudyModeTile(mode: StudyMode.exercises, onTap: onExercises),
            SizedBox(height: 10.h),
            StudyModeTile(mode: StudyMode.sentences, onTap: onSentences),
          ],
        ),
      );
}
