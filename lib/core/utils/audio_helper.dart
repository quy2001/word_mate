import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:word_mate/l10n/app_localizations.dart';

/// Đọc từ tiếng Anh bằng giọng đọc có sẵn của máy.
class AudioHelper {
  static final AudioHelper _instance = AudioHelper._internal();
  factory AudioHelper() => _instance;
  AudioHelper._internal();

  static const double _normalRate = 0.48; // rõ, tự nhiên, hợp với người học

  /// Giọng đọc của máy giãn ít hơn con số đặt vào: đo trên giọng Google và Apple,
  /// mức này lâu hơn bình thường khoảng 40-50%, vẫn liền tiếng.
  static const double _slowRate = 0.2;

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
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  Future<bool> _speak(String word, int request, {required bool isSlow}) async {
    try {
      await (_ttsReady ??= _initTts());
      if (request != _request) return true;
      await _flutterTts.stop();
      if (request != _request) return true;
      await _flutterTts.setSpeechRate(isSlow ? _slowRate : _normalRate);
      if (request != _request) return true;
      return await _flutterTts.speak(word) == 1;
    } catch (e) {
      _ttsReady = null; // cho phép thử lại ở lần bấm sau
      debugPrint('TTS speak error: $e');
      return false;
    }
  }

  /// Đọc mà không tự báo lỗi. Trả về false khi máy không đọc được.
  Future<bool> play(String word, {bool isSlow = false}) async {
    final text = word.trim();
    return text.isEmpty || await _speak(text, ++_request, isSlow: isSlow);
  }

  /// Máy không đọc được thì báo cho người dùng.
  Future<void> playWord(BuildContext context, {required String word, bool isSlow = false}) async {
    final request = ++_request;
    final text = word.trim();
    if (text.isEmpty || await _speak(text, request, isSlow: isSlow)) return;

    if (request == _request && context.mounted) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.cannotPlayAudio)),
      );
    }
  }
}
