import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:word_mate/presentation/keyboard.dart';
import 'package:word_mate/presentation/views/daily_goal/daily_goal_screen.dart';
import 'package:word_mate/presentation/views/home/home_screen.dart';
import 'package:word_mate/presentation/views/register/register_screen.dart';
import 'package:word_mate/presentation/views/topics/topic_words_screen.dart';

CustomTransitionPage<void> _fade({required LocalKey key, required Widget child}) => CustomTransitionPage(
      key: key,
      child: child,
      transitionDuration: const Duration(milliseconds: 420),
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut), child: child),
    );

class AppRouter {
  static late final GoRouter router;

  static void setupRouter({required bool isRegistered}) {
    router = GoRouter(
      observers: [KeyboardRouteObserver()],
      initialLocation: isRegistered ? '/home' : '/',
      routes: [
        GoRoute(
        path: '/',
        pageBuilder: (context, state) => _fade(
          key: state.pageKey,
          child: const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: '/daily-goal',
        pageBuilder: (context, state) => _fade(
          key: state.pageKey,
          child: const DailyGoalScreen(),
        ),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (context, state) => _fade(
          key: state.pageKey,
          child: const HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/topic-words',
        pageBuilder: (context, state) {
          final params = state.extra as Map<String, dynamic>? ?? {};
          return _fade(
            key: state.pageKey,
            child: TopicWordsScreen(
              initialTopicId: params['topicId'] as int?,
              initialTopicName: params['topicName'] as String?,
            ),
          );
        },
      ),
    ],
  );
  }
}
