import Foundation
struct Fixture: Decodable { let date: String; let level: String; let id: String }
let root = URL(fileURLWithPath: CommandLine.arguments[1])
let words = try JSONDecoder().decode([CatalogWord].self, from: Data(contentsOf: root.appendingPathComponent("test/fixtures/seed_words.json")))
let fixtures = try JSONDecoder().decode([Fixture].self, from: Data(contentsOf: root.appendingPathComponent("test/fixtures/daily_selection.json")))
var count = 0
for zone in ["Europe/Istanbul", "Europe/Berlin", "America/New_York", "Pacific/Auckland"] {
    let tz = TimeZone(identifier: zone)!
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = tz
    for f in fixtures {
        let parts = f.date.split(separator: "-").map { Int($0)! }
        for hour in [0, 12, 23] {
            let day = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: hour))!
            let selected = WordCatalog.select(words: words.reversed(), level: f.level, date: day, timeZone: tz)
            precondition(selected?.id == f.id, "Mismatch: \(zone) \(f.date) \(hour) \(f.level)")
            count += 1
        }
    }
}
precondition(WordCatalog.select(words: [], level: "A1", date: Date()) == nil)
print("Swift selection: \(count) shared-fixture checks passed.")

let imported = try JSONDecoder().decode([CatalogWord].self, from: Data(contentsOf: root.appendingPathComponent("assets/data/words.json")))
precondition(!imported.isEmpty)
for level in ["A1", "A2", "B1", "B2", "C1"] {
    precondition(WordCatalog.select(words: imported, level: level, date: Date()) != nil)
}
let sample = Data("[{\"id\":1,\"word\":\"morning\",\"meaning\":\"sabah\",\"level\":\"A1\"}]".utf8)
let adapted = try JSONDecoder().decode([CatalogWord].self, from: sample)
precondition(adapted.first?.id == "1" && adapted.first?.english == "morning" && adapted.first?.turkish == "sabah")
print("Swift catalog: \(imported.count) entries decoded with both supported schemas.")
