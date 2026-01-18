import Foundation

struct PricingConfig {
    // MARK: - Base Rates (per square foot)
    static let solidRate: Double = 3.50
    static let flakeRate: Double = 5.00
    static let metallicRate: Double = 8.00

    // MARK: - Surface Condition Multipliers
    static let surfaceConditionMultipliers: [SurfaceCondition: Double] = [
        .clean: 1.0,
        .stained: 1.15,
        .coated: 1.30,
        .cracked: 1.50
    ]

    // MARK: - Additional Coats
    static let additionalCoatRate: Double = 1.25

    // MARK: - Cove Base
    static let coveBaseRate: Double = 12.00
    static let coveBaseLinearFootRate: Double = 3.00

    // MARK: - Minimum Job Price
    static let minimumJobPrice: Double = 750.00

    // MARK: - Area Discount Tiers
    static let tier1Threshold: Double = 500   // sqft
    static let tier2Threshold: Double = 1000  // sqft
    static let tier3Threshold: Double = 2500  // sqft

    static let tier2Discount: Double = 0.05   // 5% off
    static let tier3Discount: Double = 0.10   // 10% off
    static let tier4Discount: Double = 0.15   // 15% off

    static func calculatePrice(
        sqft: Double,
        surfaceCondition: SurfaceCondition,
        coatingType: CoatingType,
        coats: Int,
        coveBase: Bool,
        coveBaseLinearFeet: Double = 0
    ) -> Double {
        guard sqft > 0 else { return 0 }

        // 1. Determine base rate by coating type
        let baseRate: Double
        switch coatingType {
        case .solid: baseRate = solidRate
        case .flake: baseRate = flakeRate
        case .metallic: baseRate = metallicRate
        }

        var total = sqft * baseRate

        // 2. Apply surface condition multiplier
        if let conditionMultiplier = surfaceConditionMultipliers[surfaceCondition] {
            total *= conditionMultiplier
        }

        // 3. Add cost for additional coats (beyond the first)
        if coats > 1 {
            total += sqft * additionalCoatRate * Double(coats - 1)
        }

        // 4. Add cove base
        if coveBase {
            total += coveBaseRate + (coveBaseLinearFeet * coveBaseLinearFootRate)
        }

        // 5. Apply Area Discounts
        var discount: Double = 0
        if sqft >= tier3Threshold {
            discount = tier4Discount
        } else if sqft >= tier2Threshold {
            discount = tier3Discount
        } else if sqft >= tier1Threshold {
            discount = tier2Discount
        }
        
        total *= (1.0 - discount)

        // 6. Enforce Minimum Price
        return max(total, minimumJobPrice).rounded(toPlaces: 2)
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
