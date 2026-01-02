import SwiftUI
import SwiftData

struct NewEstimateView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var jobName = ""
    @State private var address = ""
    @State private var sqft = ""
    @State private var surfaceCondition: SurfaceCondition = .clean
    @State private var coatingType: CoatingType = .solid
    @State private var coats = 1
    @State private var coveBase = false
    @State private var notes = ""

    var estimatedPrice: Double {
        let sqftValue = Double(sqft) ?? 0
        return PricingConfig.calculatePrice(
            sqft: sqftValue,
            surfaceCondition: surfaceCondition,
            coatingType: coatingType,
            coats: coats,
            coveBase: coveBase
        )
    }

    var isFormValid: Bool {
        !jobName.isEmpty && !address.isEmpty && !sqft.isEmpty && Double(sqft) != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Job Information") {
                    TextField("Job Name", text: $jobName)
                    TextField("Address", text: $address)
                }

                Section("Floor Details") {
                    TextField("Square Feet", text: $sqft)
                        .keyboardType(.decimalPad)

                    Picker("Surface Condition", selection: $surfaceCondition) {
                        ForEach(SurfaceCondition.allCases, id: \.self) { condition in
                            Text(condition.rawValue).tag(condition)
                        }
                    }

                    Picker("Coating Type", selection: $coatingType) {
                        ForEach(CoatingType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }

                    Stepper("Coats: \(coats)", value: $coats, in: 1...5)

                    Toggle("Cove Base", isOn: $coveBase)
                }

                Section("Notes") {
                    TextEditor(text: $notes)
                        .frame(minHeight: 100)
                }

                Section {
                    HStack {
                        Text("Estimated Price")
                            .font(.headline)
                        Spacer()
                        Text("$\(estimatedPrice, specifier: "%.2f")")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("New Estimate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEstimate()
                    }
                    .disabled(!isFormValid)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func saveEstimate() {
        let job = Job(name: jobName, address: address, status: .estimate)

        let estimate = Estimate(
            jobId: job.id,
            sqft: Double(sqft) ?? 0,
            surfaceCondition: surfaceCondition,
            coatingType: coatingType,
            coats: coats,
            coveBase: coveBase,
            notes: notes
        )

        job.estimate = estimate

        modelContext.insert(job)
        modelContext.insert(estimate)

        dismiss()
    }
}
