import Foundation
import SwiftData

@Model
final class Photo {
    var id: UUID
    var jobId: UUID
    var url: String
    var type: PhotoType
    var timestamp: Date

    init(jobId: UUID, url: String, type: PhotoType) {
        self.id = UUID()
        self.jobId = jobId
        self.url = url
        self.type = type
        self.timestamp = Date()
    }
}

enum PhotoType: String, Codable, CaseIterable {
    case before = "Before"
    case during = "During"
    case after = "After"
}
