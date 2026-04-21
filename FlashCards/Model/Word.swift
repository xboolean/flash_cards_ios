import Foundation
import SwiftData

@Model
final class Word {
    var id: UUID
    var english: String
    var russian: String
    var createdAt: Date
    var isLearned: Bool

    init(english: String, russian: String) {
        self.id = UUID()
        self.english = english
        self.russian = russian
        self.createdAt = Date()
        self.isLearned = false
    }
}

struct WordJSON: Codable {
    let english: String
    let russian: String
}
