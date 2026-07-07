import Foundation
import Combine

@MainActor
final class Store: ObservableObject {
    static let freeTierLimit = 20

    @Published var entries: [Record] = []
    @Published var settings: AppSettings = AppSettings()
    @Published var isPro: Bool = false

    private let entriesURL: URL
    private let settingsURL: URL

    init() {
        let dir = Store.appSupportDirectory()
        entriesURL = dir.appendingPathComponent("entries.json")
        settingsURL = dir.appendingPathComponent("settings.json")
        load()
        if entries.isEmpty {
            entries = Store.seedData()
            save()
        }
    }

    static func appSupportDirectory() -> URL {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let dir = base.appendingPathComponent("Vinylist", isDirectory: true)
        if !fm.fileExists(atPath: dir.path) {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    static func seedData() -> [Record] {
        [
        Record(date: Calendar.current.date(byAdding: .day, value: -0, to: Date()) ?? Date(), artist: "Sample 1", year: 1, condition: "Sample 1", notes: ""),
        Record(date: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(), artist: "Sample 2", year: 2, condition: "Sample 2", notes: ""),
        Record(date: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(), artist: "Sample 3", year: 3, condition: "Sample 3", notes: ""),
        Record(date: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(), artist: "Sample 4", year: 4, condition: "Sample 4", notes: ""),
        Record(date: Calendar.current.date(byAdding: .day, value: -4, to: Date()) ?? Date(), artist: "Sample 5", year: 5, condition: "Sample 5", notes: ""),
        Record(date: Calendar.current.date(byAdding: .day, value: -5, to: Date()) ?? Date(), artist: "Sample 6", year: 6, condition: "Sample 6", notes: "")
        ]
    }

    var canAddMore: Bool {
        isPro || entries.count < Store.freeTierLimit
    }

    @discardableResult
    func add(_ entry: Record) -> Bool {
        guard canAddMore else { return false }
        entries.insert(entry, at: 0)
        save()
        return true
    }

    func update(_ entry: Record) {
        guard let idx = entries.firstIndex(where: { $0.id == entry.id }) else { return }
        entries[idx] = entry
        save()
    }

    func delete(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
        save()
    }

    func delete(_ entry: Record) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func load() {
        let fm = FileManager.default
        if fm.fileExists(atPath: entriesURL.path),
           let data = try? Data(contentsOf: entriesURL),
           let decoded = try? JSONDecoder().decode([Record].self, from: data) {
            entries = decoded
        }
        if fm.fileExists(atPath: settingsURL.path),
           let data = try? Data(contentsOf: settingsURL),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            settings = decoded
        }
    }

    func save() {
        if let data = try? JSONEncoder().encode(entries) {
            try? data.write(to: entriesURL, options: .atomic)
        }
        if let data = try? JSONEncoder().encode(settings) {
            try? data.write(to: settingsURL, options: .atomic)
        }
    }
}
