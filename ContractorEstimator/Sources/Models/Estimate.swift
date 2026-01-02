import Foundation
import SwiftData

@Model
final class Estimate {
    var id: UUID
    var jobId: UUID
    var sqft: Double
    var surfaceCondition: SurfaceCondition
    var coatingType: CoatingType
    var coats: Int
    var coveBase: Bool
    var calculatedPrice: Double
    var notes: String

    init(jobId: UUID, sqft: Double, surfaceCondition: SurfaceCondition,
         coatingType: CoatingType, coats: Int, coveBase: Bool, notes: String = "") {
        self.id = UUID()
        self.jobId = jobId
        self.sqft = sqft
        self.surfaceCondition = surfaceCondition
        self.coatingType = coatingType
        self.coats = coats
        self.coveBase = coveBase
        self.notes = notes
        self.calculatedPrice = PricingConfig.calculatePrice(
            sqft: sqft,
            surfaceCondition: surfaceCondition,
            coatingType: coatingType,
            coats: coats,
            coveBase: coveBase
        )
    }

    func recalculatePrice() {
        self.calculatedPrice = PricingConfig.calculatePrice(
            sqft: sqft,
            surfaceCondition: surfaceCondition,
            coatingType: coatingType,
            coats: coats,
            coveBase: coveBase
        )
    }
}

enum SurfaceCondition: String, Codable, CaseIterable {
    case clean = "Clean"
    case stained = "Stained"
    case coated = "Coated"
    case cracked = "Cracked"
}

enum CoatingType: String, Codable, CaseIterable {
    case solid = "Solid"
    case flake = "Flake"
    case metallic = "Metallic"
}
