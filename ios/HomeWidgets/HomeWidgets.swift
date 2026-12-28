import SwiftUI
import WidgetKit

@main
struct HomeWidgets: WidgetBundle {
  var body: some Widget {
    TodayWidget()
    WordWidget()
  }
}

struct Entry: TimelineEntry {
  let date: Date
  let data: WidgetData?
}

/// Mỗi giờ một mốc, để đổi từ, đổi giao diện theo buổi và sang ngày mới đúng lúc.
struct HourlyProvider: TimelineProvider {
  func placeholder(in context: Context) -> Entry { Entry(date: Date(), data: WidgetData.load()) }

  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
    completion(Entry(date: Date(), data: WidgetData.load()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    let data = WidgetData.load()
    let now = Date()
    let hour = (now.timeIntervalSince1970 / 3600).rounded(.down)
    let later = (1..<12).map { Date(timeIntervalSince1970: (hour + Double($0)) * 3600) }
    completion(Timeline(entries: ([now] + later).map { Entry(date: $0, data: data) }, policy: .atEnd))
  }
}

struct TodayWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "today", provider: HourlyProvider()) { TodayView(entry: $0) }
      .configurationDisplayName("today")
      .description("todayHint")
      .supportedFamilies([.systemSmall, .systemMedium])
      .contentMarginsDisabled()
  }
}

struct WordWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "word", provider: HourlyProvider()) { WordView(entry: $0) }
      .configurationDisplayName("word")
      .description("wordHint")
      .supportedFamilies([.systemSmall, .systemMedium])
      .contentMarginsDisabled()
  }
}

/// Số từ đã học hôm nay, từ cần ôn và chuỗi ngày.
struct TodayView: View {
  let entry: Entry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    if let data = entry.data {
      let look = data.look(at: entry.date)
      let index = data.dayIndex(at: entry.date)
      let day = data.days[index]
      let art = Art(name: index == 0 ? look.wide : look.wideEmpty)
      Group {
        if family == .systemSmall {
          VStack(spacing: 0) {
            art
            VStack(alignment: .leading, spacing: 1) {
              Text(day.progress).font(display(22))
              Text(day.due).font(.system(size: 13, weight: .semibold)).foregroundColor(Color(argb: look.accent))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
          }
        } else {
          HStack(spacing: 0) {
            art
            VStack(alignment: .leading, spacing: 2) {
              Text(day.progress).font(display(34))
              Text(day.label).font(.system(size: 14))
              Text(day.due).font(.system(size: 15, weight: .semibold)).foregroundColor(Color(argb: look.accent))
                .padding(.top, 6)
              Text(day.streakLabel).font(.system(size: 14))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
          }
        }
      }
      .foregroundColor(Color(argb: look.ink))
      .surface(Color(argb: look.surface))
      .widgetURL(URL(string: "wordmate:\(day.action)"))
    } else {
      EmptyWidget()
    }
  }
}

/// Mỗi giờ một từ trong sổ của người dùng.
struct WordView: View {
  let entry: Entry
  @Environment(\.widgetFamily) private var family

  var body: some View {
    if let data = entry.data {
      let look = data.look(at: entry.date)
      let word = data.word(at: entry.date)
      let small = family == .systemSmall
      HStack(spacing: 0) {
        if !small, word != nil {
          Art(name: data.dayIndex(at: entry.date) == 0 ? look.tall : look.tallEmpty).frame(width: 118)
        }
        if let word {
          VStack(alignment: .leading, spacing: 2) {
            if !small {
              Text([data.wordTitle, word.type].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(.system(size: 13))
                .lineLimit(1)
            }
            Text(word.word).font(display(small ? 22 : 28)).lineLimit(2).minimumScaleFactor(0.6)
            if !word.ipa.isEmpty {
              Text(word.ipa).font(.system(size: 14)).foregroundColor(Color(argb: look.accent)).lineLimit(1)
            }
            Text(word.meaning).font(.system(size: 15)).lineLimit(3).padding(.top, 4)
          }
          .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
          .padding(.horizontal, 16)
          .padding(.vertical, 12)
        } else {
          Message(text: Text(data.noWords))
        }
      }
      .foregroundColor(Color(argb: look.ink))
      .surface(Color(argb: look.surface))
      .widgetURL(URL(string: word.map { "wordmate:word:\($0.id)" } ?? "wordmate:home"))
    } else {
      EmptyWidget()
    }
  }
}

private struct EmptyWidget: View {
  var body: some View {
    Message(text: Text("empty")).surface(Color(.systemBackground))
  }
}

private struct Message: View {
  let text: Text

  var body: some View {
    text.font(.system(size: 14)).multilineTextAlignment(.center).padding(14)
      .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}

/// Ảnh app đã vẽ sẵn, lấp đầy chỗ được chia.
private struct Art: View {
  let name: String

  var body: some View {
    Color.clear
      .overlay {
        if let path = WidgetData.directory?.appendingPathComponent(name).path,
          let image = UIImage(contentsOfFile: path)
        {
          picture(Image(uiImage: image).resizable()).scaledToFill()
        }
      }
      .clipped()
      .accessibilityHidden(true)
  }

  /// Giữ màu thật của ảnh khi người dùng nhuộm màu màn hình chính (iOS 18).
  @ViewBuilder private func picture(_ image: Image) -> some View {
    if #available(iOS 18.0, *) {
      image.widgetAccentedRenderingMode(.fullColor)
    } else {
      image
    }
  }
}

private func display(_ size: CGFloat) -> Font {
  .system(size: size, weight: .bold)
}

extension View {
  @ViewBuilder fileprivate func surface(_ color: Color) -> some View {
    if #available(iOS 17.0, *) {
      containerBackground(color, for: .widget)
    } else {
      frame(maxWidth: .infinity, maxHeight: .infinity).background(color)
    }
  }
}
