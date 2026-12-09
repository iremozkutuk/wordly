import Foundation

struct CatalogWord: Decodable {
    let id: String
    let english: String
    let turkish: String
    let level: String

    init(id: String, english: String, turkish: String, level: String) {
        self.id = id; self.english = english; self.turkish = turkish; self.level = level
    }
    private enum CodingKeys: String, CodingKey { case id, english, word, turkish, meaning, level }
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        if let string = try? values.decode(String.self, forKey: .id) {
            id = string.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            id = String(try values.decode(Int.self, forKey: .id))
        }
        english = try (values.decodeIfPresent(String.self, forKey: .english) ?? values.decode(String.self, forKey: .word)).trimmingCharacters(in: .whitespacesAndNewlines)
        turkish = try (values.decodeIfPresent(String.self, forKey: .turkish) ?? values.decode(String.self, forKey: .meaning)).trimmingCharacters(in: .whitespacesAndNewlines)
        level = try values.decode(String.self, forKey: .level).trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !id.isEmpty, !english.isEmpty, !turkish.isEmpty, !level.isEmpty else {
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Empty vocabulary field"))
        }
    }
}
struct SharedCatalog: Decodable {
    let version: Int
    let level: String
    let words: [CatalogWord]
}
enum WordCatalog {
    static let appGroup = "group.com.example.wordly"
    static let key = "wordly_catalog_v1"

    static func load() -> (words: [CatalogWord], level: String) {
        if let raw = UserDefaults(suiteName: appGroup)?.string(forKey: key),
           let data = raw.data(using: .utf8),
           let catalog = try? JSONDecoder().decode(SharedCatalog.self, from: data),
           catalog.version == 1,
           catalog.words.contains(where: { $0.level == catalog.level }) {
            return (catalog.words, catalog.level)
        }
        // Bundle fallback also works before the first successful App Group sync.
        if let url = Bundle.main.url(forResource: "words", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let words = try? JSONDecoder().decode([CatalogWord].self, from: data) {
            return (words, "A1")
        }
        return ([], "A1")
    }

    static func select(words: [CatalogWord], level: String, date: Date,
                       timeZone: TimeZone = .current) -> CatalogWord? {
        let eligible = words.filter { $0.level == level }.sorted { $0.id < $1.id }
        guard !eligible.isEmpty else { return nil }
        var local = Calendar(identifier: .gregorian)
        local.timeZone = timeZone
        let components = local.dateComponents([.year, .month, .day], from: date)
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(secondsFromGMT: 0)!
        guard let day = utc.date(from: components),
              let epoch = utc.date(from: DateComponents(year: 2024, month: 1, day: 1)) else { return nil }
        let days = Int(day.timeIntervalSince(epoch) / 86400)
        return eligible[((days % eligible.count) + eligible.count) % eligible.count]
    }
}
