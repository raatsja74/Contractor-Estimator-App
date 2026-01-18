import SwiftUI
import PhotosUI
import SwiftData

struct JobDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var job: Job
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var showShareSheet = false
    @State private var pdfData: Data?

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.loose) {
                // Status Timeline
                statusTimeline

                // Job Info Card
                jobInfoCard

                // Estimate Breakdown
                if let estimate = job.estimate {
                    estimateBreakdown(estimate: estimate)
                }

                // Photos Section
                photosSection
            }
            .padding(Spacing.base)
        }
        .background(Color.trueBlack)
        .navigationTitle(job.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: sharePDF) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(Color.primaryBlue)
                }
            }
        }
        .onChange(of: selectedPhotos) { _, newItems in
            Task {
                await handlePhotoSelection(newItems)
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let pdfData = pdfData {
                ShareSheet(items: [pdfData])
            }
        }
    }

    private func sharePDF() {
        HapticFeedback.selection.trigger()
        if let data = PDFExportService.generatePDF(for: job) {
            self.pdfData = data
            self.showShareSheet = true
        }
    }

    private var statusTimeline: some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            Text("STATUS")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
                .kerning(0.5)

            HStack(spacing: 0) {
                ForEach(Array(JobStatus.allCases.enumerated()), id: \.element) { index, status in
                    VStack(spacing: Spacing.tight) {
                        // Status dot
                        Circle()
                            .fill(job.status.rawValue >= status.rawValue ? statusColor(for: status) : Color.textTertiary.opacity(0.3))
                            .frame(width: 12, height: 12)
                            .overlay(
                                Circle()
                                    .strokeBorder(Color.trueBlack, lineWidth: 2)
                            )

                        // Status label
                        Text(status.rawValue)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(job.status == status ? Color.textPrimary : Color.textTertiary)
                    }
                    .onTapGesture {
                        HapticFeedback.selection.trigger()
                        withAnimation(Animations.dotFill) {
                            job.status = status
                        }
                    }

                    if index < JobStatus.allCases.count - 1 {
                        Rectangle()
                            .fill(job.status.rawValue > status.rawValue ? Color.textSecondary : Color.textTertiary.opacity(0.3))
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(Spacing.base)
        .background(Color.glassSurface)
        .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusLarge))
    }

    private var jobInfoCard: some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            Text("JOB INFORMATION")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
                .kerning(0.5)

            VStack(alignment: .leading, spacing: Spacing.tight) {
                HStack {
                    Text("Name")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                    Text(job.name)
                        .font(Typography.body)
                        .foregroundStyle(Color.textPrimary)
                }

                Divider()
                    .background(Color.divider)

                HStack {
                    Text("Address")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                    Text(job.address)
                        .font(Typography.body)
                        .foregroundStyle(Color.textPrimary)
                        .multilineTextAlignment(.trailing)
                }

                Divider()
                    .background(Color.divider)

                HStack {
                    Text("Created")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                    Text(job.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(Typography.body)
                        .foregroundStyle(Color.textPrimary)
                }
            }
            .padding(Spacing.base)
            .background(Color.glassSurface)
            .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
        }
    }

    private func estimateBreakdown(estimate: Estimate) -> some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            Text("ESTIMATE BREAKDOWN")
                .font(Typography.caption)
                .foregroundStyle(Color.textTertiary)
                .kerning(0.5)

            VStack(spacing: Spacing.radiusMedium) {
                // Details
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    estimateRow(label: "Square Feet", value: "\(estimate.sqft, specifier: "%.0f") sq ft")
                    Divider().background(Color.divider)
                    estimateRow(label: "Surface Condition", value: estimate.surfaceCondition.rawValue)
                    Divider().background(Color.divider)
                    estimateRow(label: "Coating Type", value: estimate.coatingType.rawValue)
                    Divider().background(Color.divider)
                    estimateRow(label: "Number of Coats", value: "\(estimate.coats)")
                    Divider().background(Color.divider)
                    estimateRow(label: "Cove Base", value: estimate.coveBase ? "Yes" : "No")
                }
                .padding(Spacing.base)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))

                // Notes if available
                if !estimate.notes.isEmpty {
                    VStack(alignment: .leading, spacing: Spacing.tight) {
                        Text("NOTES")
                            .font(Typography.caption)
                            .foregroundStyle(Color.textTertiary)
                            .kerning(0.5)

                        Text(estimate.notes)
                            .font(Typography.body)
                            .foregroundStyle(Color.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.base)
                    .background(Color.glassSurface)
                    .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
                }

                // Total Price - Hero Display
                VStack(spacing: Spacing.tight) {
                    Text("TOTAL PRICE")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textTertiary)
                        .kerning(0.5)

                    Text("$\(estimate.calculatedPrice, specifier: "%.2f")")
                        .font(.system(size: 56, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.successGreen)
                }
                .frame(maxWidth: .infinity)
                .padding(Spacing.loose)
                .background(
                    RoundedRectangle(cornerRadius: Spacing.radiusLarge)
                        .fill(Color.successGreen.opacity(0.1))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Spacing.radiusLarge)
                        .strokeBorder(Color.successGreen.opacity(0.3), lineWidth: 2)
                )
            }
        }
    }

    private func estimateRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .font(Typography.body)
                .foregroundStyle(Color.textPrimary)
        }
    }

    private var photosSection: some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            HStack {
                Text("PHOTOS")
                    .font(Typography.caption)
                    .foregroundStyle(Color.textTertiary)
                    .kerning(0.5)

                Spacer()

                PhotosPicker(selection: $selectedPhotos, matching: .images) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 12, weight: .bold))
                        Text("Add")
                            .font(Typography.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(Color.primaryBlue)
                    .padding(.horizontal, Spacing.radiusMedium)
                    .padding(.vertical, Spacing.tight)
                    .background(Color.primaryBlue.opacity(0.15))
                    .clipShape(Capsule())
                }
            }

            if job.photos.isEmpty {
                VStack(spacing: Spacing.radiusMedium) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 40))
                        .foregroundStyle(Color.textTertiary)

                    Text("No photos yet")
                        .font(Typography.body)
                        .foregroundStyle(Color.textSecondary)

                    Text("Photos will be stored locally on this device")
                        .font(Typography.caption)
                        .foregroundStyle(Color.textTertiary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(Spacing.xLoose)
                .background(Color.glassSurface)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusLarge))
            } else {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Spacing.radiusMedium) {
                    ForEach(job.photos) { photo in
                        PhotoCard(photo: photo)
                    }
                }
            }
        }
    }

    private func statusColor(for status: JobStatus) -> Color {
        switch status {
        case .estimate:
            return .primaryBlue
        case .scheduled:
            return .warningAmber
        case .inProgress:
            return Color(hex: "#BF5AF2")
        case .complete:
            return .successGreen
        }
    }

    private func handlePhotoSelection(_ items: [PhotosPickerItem]) async {
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {
                let photo = Photo(
                    jobId: job.id,
                    url: "local://photo_\(UUID().uuidString)",
                    type: determinePhotoType()
                )
                job.photos.append(photo)
                modelContext.insert(photo)
            }
        }
        selectedPhotos.removeAll()
        HapticFeedback.success.trigger()
    }

    private func determinePhotoType() -> PhotoType {
        switch job.status {
        case .estimate, .scheduled:
            return .before
        case .inProgress:
            return .during
        case .complete:
            return .after
        }
    }

    private func deletePhotos(at offsets: IndexSet) {
        for index in offsets {
            let photo = job.photos[index]
            modelContext.delete(photo)
            job.photos.remove(at: index)
        }
    }
}

struct PhotoCard: View {
    let photo: Photo

    var typeColor: Color {
        switch photo.type {
        case .before:
            return .primaryBlue
        case .during:
            return .warningAmber
        case .after:
            return .successGreen
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.tight) {
            // Photo placeholder
            RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                .fill(Color.glassSurface)
                .aspectRatio(1.0, contentMode: .fit)
                .overlay(
                    Image(systemName: "photo")
                        .font(.title)
                        .foregroundStyle(Color.textTertiary)
                )

            // Photo info
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(typeColor)
                        .frame(width: 6, height: 6)
                    Text(photo.type.rawValue)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color.textPrimary)
                }

                Text(photo.timestamp.formatted(date: .abbreviated, time: .shortened))
                    .font(.system(size: 10))
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(Spacing.tight)
        .background(Color.surface)
        .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusMedium))
    }
}
