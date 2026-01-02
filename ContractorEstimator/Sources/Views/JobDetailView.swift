import SwiftUI
import PhotosUI
import SwiftData

struct JobDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var job: Job
    @State private var selectedPhotos: [PhotosPickerItem] = []

    var body: some View {
        List {
            Section("Job Information") {
                LabeledContent("Name", value: job.name)
                LabeledContent("Address", value: job.address)

                Picker("Status", selection: $job.status) {
                    ForEach(JobStatus.allCases, id: \.self) { status in
                        Text(status.rawValue).tag(status)
                    }
                }

                LabeledContent("Created", value: job.createdAt.formatted(date: .abbreviated, time: .shortened))
            }

            if let estimate = job.estimate {
                Section("Estimate Details") {
                    LabeledContent("Square Feet", value: "\(estimate.sqft, specifier: "%.0f")")
                    LabeledContent("Surface Condition", value: estimate.surfaceCondition.rawValue)
                    LabeledContent("Coating Type", value: estimate.coatingType.rawValue)
                    LabeledContent("Coats", value: "\(estimate.coats)")
                    LabeledContent("Cove Base", value: estimate.coveBase ? "Yes" : "No")

                    if !estimate.notes.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Notes")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(estimate.notes)
                        }
                    }

                    HStack {
                        Text("Total Price")
                            .font(.headline)
                        Spacer()
                        Text("$\(estimate.calculatedPrice, specifier: "%.2f")")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.green)
                    }
                }
            }

            Section {
                PhotosPickerButton(selectedPhotos: $selectedPhotos)
            } header: {
                Text("Photos")
            } footer: {
                Text("Photos will be stored locally on this device")
                    .font(.caption)
            }

            if !job.photos.isEmpty {
                Section("Photo Gallery") {
                    ForEach(job.photos) { photo in
                        PhotoRowView(photo: photo)
                    }
                    .onDelete(perform: deletePhotos)
                }
            }
        }
        .navigationTitle(job.name)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedPhotos) { _, newItems in
            Task {
                await handlePhotoSelection(newItems)
            }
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

struct PhotosPickerButton: View {
    @Binding var selectedPhotos: [PhotosPickerItem]

    var body: some View {
        PhotosPicker(selection: $selectedPhotos, matching: .images) {
            Label("Add Photos", systemImage: "photo.on.rectangle.angled")
        }
    }
}

struct PhotoRowView: View {
    let photo: Photo

    var body: some View {
        HStack {
            Image(systemName: "photo")
                .font(.title2)
                .foregroundStyle(.secondary)
                .frame(width: 50, height: 50)
                .background(Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(photo.type.rawValue)
                    .font(.headline)

                Text(photo.timestamp.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
