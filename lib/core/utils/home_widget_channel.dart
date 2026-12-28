import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Các loại widget ngoài màn hình chính.
enum PhoneWidget { today, word }

/// Cầu nối tới widget của Android và iOS.
class HomeWidgetChannel {
  static const _channel = MethodChannel('word_mate/home_widget');

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// Thư mục mà widget đọc được, null nếu máy chưa cấp (iOS thiếu App Group).
  Future<String?> directory() => _channel.invokeMethod<String>('directory');

  /// Lưu dữ liệu và vẽ lại các widget đang có trên màn hình chính.
  Future<void> update(String json) => _channel.invokeMethod('update', json);

  /// Việc cần mở khi người dùng chạm vào widget; đọc xong thì xoá.
  Future<String?> takeAction() => _channel.invokeMethod<String>('takeAction');

  /// Chạm vào widget khi app đang chạy.
  void onAction(VoidCallback callback) => _channel.setMethodCallHandler((call) async {
        if (call.method == 'onAction') callback();
      });

  /// Máy cho thêm widget thẳng từ app (Android 8 trở lên, tuỳ màn hình chính).
  Future<bool> canPin() async => await _channel.invokeMethod<bool>('canPin') ?? false;

  Future<void> pin(PhoneWidget widget) => _channel.invokeMethod('pin', widget.name);
}
