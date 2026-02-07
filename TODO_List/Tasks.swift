import Foundation

struct TaskItem: Identifiable, Equatable, Codable {
    let id: UUID
    var title: String
    var details: String
    var emoji: String
    var createdAt: Date
    var isDone: Bool

    init(id: UUID = UUID(),
         title: String,
         details: String,
         emoji: String,
         createdAt: Date = .now,
         isDone: Bool = false) {

        self.id = id
        self.title = title
        self.details = details
        self.emoji = emoji
        self.createdAt = createdAt
        self.isDone = isDone
    }
}
