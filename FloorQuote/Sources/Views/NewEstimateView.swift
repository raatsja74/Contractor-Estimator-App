import SwiftUI
import SwiftData
import PhotosUI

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

    // AI Analysis State
    @State private var isAnalyzing = false
    @State private var selectedAnalysisPhoto: PhotosPickerItem?
    @State private var analysisError: String?
    @State private var showAnalysisError = false
    @State private var confidenceScore: Double?

    private let visionService = LLMVisionService()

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
            ScrollView {
                VStack(spacing: Spacing.loose) {
                    aiScanSection
                    jobInfoSection
                    floorDetailsSection
                    notesSection
                    priceSection

                    PrimaryButton(
                        title: "Save Estimate",
                        action: {
                            HapticFeedback.success.trigger()
                            saveEstimate()
                        },
                        isDisabled: !isFormValid
                    )
                    .padding(.top, Spacing.tight)
                }
                .padding(Spacing.base)
            }
            .background(Color.trueBlack)
            .navigationTitle("New Estimate")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        HapticFeedback.selection.trigger()
                        dismiss()
                    }
                    .foregroundStyle(Color.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: selectedAnalysisPhoto) { _, newItem in
            if let newItem {
                Task {
                    await analyzePhoto(newItem)
                }
            }
        }
        .alert("Analysis Error", isPresented: $showAnalysisError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(analysisError ?? "An unknown error occurred.")
        }
    }

    private var aiScanSection: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            HStack {
                Text("AI ASSISTANCE")
                    .font(Typography.caption)
                    .foregroundStyle(Color.textTertiary)
                    .kerning(0.5)
                
                Spacer()
                
                if let score = confidenceScore {
                    confidenceBadge(score: score)
                }
            }

            if isAnalyzing {
                HStack(spacing: Spacing.radiusMedium) {
                    Circle()
                        .fill(Color.primaryBlue.opacity(0.2))
                        .frame(width: 24, height: 24)
                        .overlay(
                            Image(systemName: "sparkles")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.primaryBlue)
                        )
                        .shimmer()
                    
                    Text("AI is analyzing your photo...")
                        .font(Typography.body)
                        .foregroundStyle(Color.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(Spacing.base)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusLarge))
            } else {
                PhotosPicker(selection: $selectedAnalysisPhoto, matching: .images) {
                    HStack {
                        Image(systemName: "sparkles")
                            .font(.title3)
                        Text("Smart Scan Floor (AI)")
                            .font(Typography.body)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(Color.primaryBlue)
                    .frame(maxWidth: .infinity)
                    .padding(Spacing.base)
                    .background(Color.primaryBlue.opacity(0.15))
                    .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusLarge))
                }
            }

            Text("Analyze a photo of the floor to auto-fill condition and generate scope notes.")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
        }
    }

    @ViewBuilder
    private func confidenceBadge(score: Double) -> some View {
        HStack(spacing: 4) {
            Image(systemName: score < 0.6 ? "exclamationmark.triangle.fill" : "checkmark.shield.fill")
            Text("\(Int(score * 100))% Confidence")
        }
        .font(Typography.badge)
        .foregroundStyle(score < 0.6 ? Color.warningAmber : Color.successGreen)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill((score < 0.6 ? Color.warningAmber : Color.successGreen).opacity(0.15))
        )
    }

    private var jobInfoSection: some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            Text("JOB INFORMATION")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
                .kerning(0.5)

            TextField("Job Name", text: $jobName)
                .font(Typography.body)
                .foregroundStyle(Color.textPrimary)
                .padding(Spacing.base)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
                .overlay(
                    RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                        .stroke(confidenceScore != nil && confidenceScore! < 0.6 ? Color.warningAmber.opacity(0.5) : Color.clear, lineWidth: 1)
                )

            TextField("Address", text: $address)
                .font(Typography.body)
                .foregroundStyle(Color.textPrimary)
                .padding(Spacing.base)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
        }
    }

    private var floorDetailsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            Text("FLOOR DETAILS")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
                .kerning(0.5)

            TextField("Square Feet", text: $sqft)
                .font(Typography.body)
                .foregroundStyle(Color.textPrimary)
                .keyboardType(.decimalPad)
                .padding(Spacing.base)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))

            // Surface Condition Picker
            VStack(alignment: .leading, spacing: Spacing.tight) {
                HStack {
                    Text("Surface Condition")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textSecondary)
                    
                    if confidenceScore != nil && confidenceScore! < 0.6 {
                        Text("(AI Unsure)")
                            .font(Typography.caption)
                            .foregroundStyle(Color.warningAmber)
                    }
                }

                Picker("Surface Condition", selection: $surfaceCondition) {
                    ForEach(SurfaceCondition.allCases, id: \.self) { condition in
                        Text(condition.rawValue).tag(condition)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: surfaceCondition) { _, _ in
                    HapticFeedback.selection.trigger()
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(confidenceScore != nil && confidenceScore! < 0.6 ? Color.warningAmber.opacity(0.5) : Color.clear, lineWidth: 1)
                )
            }

            // Coating Type Picker
            VStack(alignment: .leading, spacing: Spacing.tight) {
                Text("Coating Type")
                    .font(Typography.caption)
                    .foregroundStyle(Color.textSecondary)

                Picker("Coating Type", selection: $coatingType) {
                    ForEach(CoatingType.allCases, id: \.self) { type in
                        Text(type.rawValue).tag(type)
                    }
                }
                .pickerStyle(.segmented)
                .onChange(of: coatingType) { _, _ in
                    HapticFeedback.selection.trigger()
                }
            }

            // Coats Stepper
            HStack {
                Text("Number of Coats")
                    .font(Typography.body)
                    .foregroundStyle(Color.textPrimary)
                Spacer()
                Stepper("\(coats)", value: $coats, in: 1...5)
                    .font(Typography.priceMono)
                    .onChange(of: coats) { _, _ in
                        HapticFeedback.selection.trigger()
                    }
            }
            .padding(Spacing.base)
            .background(Color.glassSurface)
            .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))

            // Cove Base Toggle
            Toggle(isOn: $coveBase) {
                Text("Cove Base")
                    .font(Typography.body)
                    .foregroundStyle(Color.textPrimary)
            }
            .padding(Spacing.base)
            .background(Color.glassSurface)
            .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
            .tint(Color.primaryBlue)
            .onChange(of: coveBase) { _, _ in
                HapticFeedback.selection.trigger()
            }
        }
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            Text("NOTES")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
                .kerning(0.5)

            TextEditor(text: $notes)
                .font(Typography.body)
                .foregroundStyle(Color.textPrimary)
                .frame(minHeight: 100)
                .padding(Spacing.tight)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
                .scrollContentBackground(.hidden)
                .overlay(
                    RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                        .stroke(confidenceScore != nil && confidenceScore! < 0.6 ? Color.warningAmber.opacity(0.5) : Color.clear, lineWidth: 1)
                )
        }
    }

    private var priceSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("ESTIMATED PRICE")
                    .font(Typography.caption)
                    .foregroundStyle(Color.textTertiary)
                    .kerning(0.5)

                Text("$\(estimatedPrice, specifier: "%.2f")")
                    .font(.system(size: 48, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.successGreen)
            }
            Spacer()
        }
        .padding(Spacing.base)
        .background(
            RoundedRectangle(cornerRadius: Spacing.radiusLarge)
                .fill(Color.successGreen.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: Spacing.radiusLarge)
                .strokeBorder(Color.successGreen.opacity(0.3), lineWidth: 1)
        )
    }

    private func analyzePhoto(_ item: PhotosPickerItem) async {
        isAnalyzing = true
        analysisError = nil
        confidenceScore = nil

        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let uiImage = UIImage(data: data) else {
                throw NSError(domain: "NewEstimateView", code: 400, userInfo: [NSLocalizedDescriptionKey: "Could not load image data."])
            }

            let result = try await visionService.analyzeFloorPhoto(image: uiImage)

            await MainActor.run {
                // Map result to surface condition
                if let mappedCondition = SurfaceCondition.allCases.first(where: { $0.rawValue.lowercased() == result.surfaceCondition.lowercased() }) {
                    self.surfaceCondition = mappedCondition
                }
                
                self.confidenceScore = result.confidenceScore

                // Append notes and recommendations
                let newNotes = """
                AI ANALYSIS:
                Condition: \(result.surfaceCondition)
                Confidence: \(Int(result.confidenceScore * 100))%
                Observations: \(result.notes)
                Recommendations: \(result.recommendations)
                """

                if self.notes.isEmpty {
                    self.notes = newNotes
                } else {
                    self.notes += "\n\n" + newNotes
                }

                isAnalyzing = false
                selectedAnalysisPhoto = nil
                
                if result.confidenceScore < 0.6 {
                    HapticFeedback.warning.trigger()
                } else {
                    HapticFeedback.success.trigger()
                }
            }
        } catch {
            await MainActor.run {
                self.analysisError = error.localizedDescription
                self.showAnalysisError = true
                self.isAnalyzing = false
                self.selectedAnalysisPhoto = nil
                HapticFeedback.error.trigger()
            }
        }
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
