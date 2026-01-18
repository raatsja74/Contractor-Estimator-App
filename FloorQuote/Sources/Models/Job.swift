import Foundation
import SwiftData

@Model
final class Job {
    var id: UUID
    var name: String
    var address: String
    var status: JobStatus
    var createdAt: Date

    @Relationship(deleteRule: .cascade) var estimate: Estimate?
    @Relationship(deleteRule: .cascade) var photos: [Photo] = []

    init(name: String, address: String, status: JobStatus = .estimate) {
        self.id = UUID()
        self.name = name
        self.address = address
        self.status = status
        self.createdAt = Date()
    }
}

enum JobStatus: String, Codable, CaseIterable {
    case estimate = "Estimate"
    case scheduled = "Scheduled"
    case inProgress = "In Progress"
    case complete = "Complete"
}
