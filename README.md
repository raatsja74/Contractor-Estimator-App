# Contractor Estimator

A floor coating job estimator iOS app built with SwiftUI and SwiftData.

## Features

- Job list with filtering by status (estimate/scheduled/in-progress/complete)
- Create new estimates with customizable parameters
- Track job details and progress photos
- Local data persistence with SwiftData
- Clean, professional dark mode interface

## Tech Stack

- SwiftUI
- SwiftData (local persistence)
- iOS native patterns

## Data Models

### Job
- Name, address, status
- Created date
- Related estimate and photos

### Estimate
- Square footage
- Surface condition (clean/stained/coated/cracked)
- Coating type (solid/flake/metallic)
- Number of coats
- Cove base option
- Calculated price based on configurable rates

### Photo
- Job reference
- Photo type (before/during/after)
- Timestamp

## Pricing Configuration

The pricing logic is centralized in `PricingConfig.swift` with placeholder values. Update the following constants with real rates:

- `basePricePerSqft`
- `surfaceConditionMultipliers`
- `coatingTypeMultipliers`
- `additionalCoatPrice`
- `coveBasePricePerSqft`

## Future Enhancements

Not currently implemented:
- Auth/CloudKit sync
- AI features
- Camera capture (currently photo library picker only)
- Multi-tenant/contractor types

## Building

This is a SwiftUI app that requires Xcode 15+ and iOS 17+.

1. Open the project in Xcode
2. Select your target device
3. Build and run
