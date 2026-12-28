import SwiftUI

/// Dữ liệu do app (home_widget_sync.dart) ghi sẵn cho widget.
struct WidgetData: Decodable {
  struct Look: Decodable {
    let fromHour: Int
    let surface, ink, accent: String
    let wide, wideEmpty, tall, tallEmpty: String
  }

  struct Day: Decodable {
    let from: Double
    let progress, label, due, streakLabel, action: String
  }

  struct Word: Decodable {
    let id: Int
    let word, ipa, meaning, type: String
  }

  let looks: [Look]
  let days: [Day]
  let wordTitle, noWords: String
  let words: [Word]

  static let directory: URL? = {
    guard let group = Bundle.main.object(forInfoDictionaryKey: "AppGroupId") as? String else { return nil }
    return FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: group)?
      .appendingPathComponent("home_widget", isDirectory: true)
  }()

  /// nil nếu chưa mở app lần nào.
  static func load() -> WidgetData? {
    guard let url = directory?.appendingPathComponent("data.json"), let json = try? Data(contentsOf: url),
      let data = try? JSONDecoder().decode(WidgetData.self, from: json),
      !data.looks.isEmpty, !data.days.isEmpty
    else { return nil }
    return data
  }

  func look(at date: Date) -> Look {
    let hour = Calendar.current.component(.hour, from: date)
    return looks.last { $0.fromHour <= hour } ?? looks[looks.count - 1]
  }

  func dayIndex(at date: Date) -> Int {
    days.lastIndex { $0.from <= date.timeIntervalSince1970 } ?? 0
  }

  func word(at date: Date) -> Word? {
    words.isEmpty ? nil : words[Int(date.timeIntervalSince1970 / 3600) % words.count]
  }
}

extension Color {
  /// Màu dạng #AARRGGBB.
  init(argb: String) {
    let value = UInt32(argb.dropFirst(), radix: 16) ?? 0xFF00_0000
    self.init(
      .sRGB,
      red: Double(value >> 16 & 0xFF) / 255,
      green: Double(value >> 8 & 0xFF) / 255,
      blue: Double(value & 0xFF) / 255,
      opacity: Double(value >> 24) / 255)
  }
}
