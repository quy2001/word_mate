import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:word_mate/l10n/app_localizations.dart';

/// Đọc từ tiếng Anh bằng giọng đọc có sẵn của máy.
class AudioHelper {
  static final AudioHelper _instance = AudioHelper._internal();
  factory AudioHelper() => _instance;
  AudioHelper._internal();

  final FlutterTts _flutterTts = FlutterTts();
  Future<void>? _ttsReady;

  /// Tăng mỗi lần bấm nghe, để lượt cũ chuẩn bị xong muộn không đọc đè lượt mới.
  int _request = 0;

  Future<void> _initTts() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      // Gạt nút im lặng vẫn nghe được, và chỉ làm nhỏ nhạc đang phát
      await _flutterTts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [IosTextToSpeechAudioCategoryOptions.duckOthers],
      );
    }
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(0.48); // Clear, natural speed for learning
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<bool> _speak(String word, int request) async {
    try {
      await (_ttsReady ??= _initTts());
      if (request != _request) return true;
      await _flutterTts.stop();
      if (request != _request) return true;
      return await _flutterTts.speak(word) == 1;
    } catch (e) {
      _ttsReady = null; // cho phép thử lại ở lần bấm sau
      debugPrint('TTS speak error: $e');
      return false;
    }
  }

  /// Đọc mà không tự báo lỗi. Trả về false khi máy không đọc được.
  Future<bool> play(String word) async {
    final text = word.trim();
    return text.isEmpty || await _speak(text, ++_request);
  }

  /// Máy không đọc được thì báo cho người dùng.
  Future<void> playWord(BuildContext context, {required String word}) async {
    final request = ++_request;
    final text = word.trim();
    if (text.isEmpty || await _speak(text, request)) return;

    if (request == _request && context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cannotPlayAudio)),
      );
    }
  }
}
