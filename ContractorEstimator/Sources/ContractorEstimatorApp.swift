import SwiftUI
import SwiftData

@main
struct ContractorEstimatorApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [Job.self, Estimate.self, Photo.self])
    }
}
