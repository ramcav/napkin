import Foundation

struct Note: Codable, Equatable {
    var id: UUID = UUID()
    var text: String = ""
    var shredAt: Date
}
