import Foundation

struct Record: Identifiable, Codable, Equatable {
    let id: UUID
    var date: Date
    var artist: String
    var year: Int
    var condition: String
    var notes: String

    init(id: UUID = UUID(), date: Date = Date(), artist: String = "", year: Int = 0, condition: String = "", notes: String = "") {
        self.id = id
        self.date = date
        self.artist = artist
        self.year = year
        self.condition = condition
        self.notes = notes
    }
}

struct AppSettings: Codable, Equatable {
    var remindersEnabled: Bool = true
    var metricUnits: Bool = false
    var includeInStreak: Bool = true
}
