import Foundation

struct PricingConfig {
    // Placeholder pricing values - update these with real rates
    static let basePricePerSqft: Double = 5.0

    static let surfaceConditionMultipliers: [SurfaceCondition: Double] = [
        .clean: 1.0,
        .stained: 1.15,
        .coated: 1.25,
        .cracked: 1.35
    ]

    static let coatingTypeMultipliers: [CoatingType: Double] = [
        .solid: 1.0,
        .flake: 1.2,
        .metallic: 1.5
    ]

    static let additionalCoatPrice: Double = 2.0 // per sqft per coat beyond first
    static let coveBasePricePerSqft: Double = 3.0

    static func calculatePrice(
        sqft: Double,
        surfaceCondition: SurfaceCondition,
        coatingType: CoatingType,
        coats: Int,
        coveBase: Bool
    ) -> Double {
        var total = sqft * basePricePerSqft

        // Apply surface condition multiplier
        if let conditionMultiplier = surfaceConditionMultipliers[surfaceCondition] {
            total *= conditionMultiplier
        }

        // Apply coating type multiplier
        if let coatingMultiplier = coatingTypeMultipliers[coatingType] {
            total *= coatingMultiplier
        }

        // Add cost for additional coats (beyond the first)
        if coats > 1 {
            total += sqft * additionalCoatPrice * Double(coats - 1)
        }

        // Add cove base if needed
        if coveBase {
            total += sqft * coveBasePricePerSqft
        }

        return total.rounded(toPlaces: 2)
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
