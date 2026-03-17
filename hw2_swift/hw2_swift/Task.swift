import Foundation

struct Task {
    let id: UUID
    let title: String
    let details: String?
    let priority: Int
    let isFlagged: Bool
    let dueDate: Date?
    let isDone: Bool
}
