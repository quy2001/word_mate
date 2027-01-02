import 'package:flutter_test/flutter_test.dart';
import 'package:word_mate/presentation/theme/scenes/scene_view.dart';

void main() {
  late ScenePace pace;
  late Duration now;
  setUp(() {
    pace = ScenePace();
    now = Duration.zero;
  });

  void run(int seconds, int gapMs) {
    final end = now + Duration(seconds: seconds);
    while (now < end) {
      pace.tick(now += Duration(milliseconds: gapMs));
    }
  }

  test('máy đủ nhanh, hoặc chỉ khựng lúc mở app, thì giữ nguyên', () {
    run(3, 40);
    run(60, 16);
    expect(pace.isHalved, isFalse);
    for (var i = 0; i < 50; i++) {
      run(1, 16);
      now += const Duration(milliseconds: 400);
    }
    expect(pace.isHalved, isFalse);
  });

  test('máy yếu thì giảm một nửa, quá yếu mới đứng yên', () {
    run(5, 33);
    expect((pace.isHalved, pace.isStill), (true, false));
    // Giảm rồi thì nhịp màn hình đều lại
    run(30, 17);
    expect(pace.isStill, isFalse);
    run(6, 36);
    expect(pace.isStill, isTrue);
  });
}
