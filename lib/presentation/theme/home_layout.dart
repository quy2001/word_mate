import 'package:equatable/equatable.dart';

/// Các widget xếp được trên trang chủ.
enum HomeWidgetType { greeting, review, goal, stats, words, tasks, progress, tree, practice }

/// Thứ tự và trạng thái bật/tắt của widget trên trang chủ.
class HomeLayout extends Equatable {
  final List<HomeWidgetType> order;
  final Set<HomeWidgetType> hidden;

  const HomeLayout(this.order, this.hidden);

  static const classicDefault = HomeLayout([
    HomeWidgetType.greeting,
    HomeWidgetType.review,
    HomeWidgetType.practice,
    HomeWidgetType.goal,
    HomeWidgetType.stats,
    HomeWidgetType.words,
    HomeWidgetType.tasks,
    HomeWidgetType.progress,
    HomeWidgetType.tree,
  ], {
    HomeWidgetType.words,
    HomeWidgetType.tasks,
    HomeWidgetType.progress,
    HomeWidgetType.tree,
  });

  /// Lời chào và mục tiêu đã có trong cảnh nên mặc định không lặp lại bên dưới.
  static const sceneDefault = HomeLayout([
    HomeWidgetType.words,
    HomeWidgetType.practice,
    HomeWidgetType.tasks,
    HomeWidgetType.progress,
    HomeWidgetType.tree,
    HomeWidgetType.stats,
    HomeWidgetType.review,
    HomeWidgetType.goal,
    HomeWidgetType.greeting,
  ], {
    HomeWidgetType.review,
    HomeWidgetType.goal,
    HomeWidgetType.greeting,
  });

  static HomeLayout defaultFor({required bool scene}) => scene ? sceneDefault : classicDefault;

  Iterable<HomeWidgetType> get visible => order.where((w) => !hidden.contains(w));

  HomeLayout toggle(HomeWidgetType type) => HomeLayout(
        order,
        hidden.contains(type) ? hidden.difference({type}) : {...hidden, type},
      );

  HomeLayout move(int from, int to) {
    final next = [...order];
    next.insert(to, next.removeAt(from));
    return HomeLayout(next, hidden);
  }

  /// Dạng "words,tasks,-goal": dấu trừ là đang tắt.
  String encode() => order.map((w) => '${hidden.contains(w) ? '-' : ''}${w.name}').join(',');

  /// Bỏ qua tên lạ; widget còn thiếu (app có thêm widget mới) được xếp cuối và tắt.
  /// Riêng phần luyện tập là lối vào của một chức năng nên được bật sẵn.
  static HomeLayout decode(String? text, {required bool scene}) {
    final order = <HomeWidgetType>[];
    final hidden = <HomeWidgetType>{};
    for (final raw in (text ?? '').split(',')) {
      final off = raw.startsWith('-');
      final type = HomeWidgetType.values.asNameMap()[off ? raw.substring(1) : raw];
      if (type == null || order.contains(type)) continue;
      order.add(type);
      if (off) hidden.add(type);
    }
    if (order.isEmpty) return defaultFor(scene: scene);
    if (!order.contains(HomeWidgetType.practice)) {
      final before = scene ? HomeWidgetType.words : HomeWidgetType.review;
      order.insert(order.indexOf(before) + 1, HomeWidgetType.practice);
    }
    final missing = HomeWidgetType.values.where((w) => !order.contains(w)).toList();
    return HomeLayout([...order, ...missing], {...hidden, ...missing});
  }

  @override
  List<Object?> get props => [order, hidden];
}
