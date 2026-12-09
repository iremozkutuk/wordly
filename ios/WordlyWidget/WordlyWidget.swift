import SwiftUI
import WidgetKit

struct WordEntry: TimelineEntry {
    let date: Date
    let word: CatalogWord?
}
struct WordProvider: TimelineProvider {
    func placeholder(in context: Context) -> WordEntry {
        WordEntry(date: Date(), word: CatalogWord(id: "a1-000", english: "apple", turkish: "elma", level: "A1"))
    }
    func getSnapshot(in context: Context, completion: @escaping (WordEntry) -> Void) {
        let catalog = WordCatalog.load()
        completion(WordEntry(date: Date(), word: WordCatalog.select(words: catalog.words, level: catalog.level, date: Date())))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<WordEntry>) -> Void) {
        let catalog = WordCatalog.load()
        let now = Date()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let start = calendar.startOfDay(for: now)
        let entries = (0..<14).compactMap { offset -> WordEntry? in
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            return WordEntry(date: offset == 0 ? now : day,
                             word: WordCatalog.select(words: catalog.words, level: catalog.level, date: day))
        }
        // Midnight dates use calendar arithmetic, including daylight-saving changes.
        let refresh = calendar.date(byAdding: .day, value: 13, to: start) ?? now.addingTimeInterval(86400)
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}
struct WordWidgetView: View {
    let entry: WordEntry
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                Image(systemName: "sparkle")
                Text("WORDLY").tracking(1.5)
            }.font(.system(size: 9, weight: .semibold))
            Text(entry.word?.english ?? "Wordly").font(.headline).lineLimit(1).minimumScaleFactor(0.6)
            Text(entry.word?.turkish ?? "Uygulamayı aç / Open app").font(.caption).lineLimit(1).minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .widgetURL(URL(string: entry.word.map { "wordly:///word/\($0.id)" } ?? "wordly:///"))
        .accessibilityElement(children: .combine)
    }
}
@main
struct WordlyWidget: Widget {
    let kind = "WordlyWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WordProvider()) { entry in
            if #available(iOSApplicationExtension 17.0, *) {
                WordWidgetView(entry: entry).containerBackground(.clear, for: .widget)
            } else {
                WordWidgetView(entry: entry)
            }
        }
        .configurationDisplayName("Wordly · Günün kelimesi")
        .description("Her gün bir İngilizce kelime ve Türkçe anlamı.")
        .supportedFamilies([.accessoryRectangular])
    }
}
