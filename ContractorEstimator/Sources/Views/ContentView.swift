import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var jobs: [Job]
    @State private var showingNewEstimate = false
    @State private var selectedFilter: JobStatus?

    var filteredJobs: [Job] {
        if let filter = selectedFilter {
            return jobs.filter { $0.status == filter }
        }
        return jobs
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterBar

                if filteredJobs.isEmpty {
                    emptyState
                } else {
                    jobsList
                }
            }
            .navigationTitle("Jobs")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNewEstimate = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingNewEstimate) {
                NewEstimateView()
            }
        }
        .preferredColorScheme(.dark)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                FilterChip(title: "All", isSelected: selectedFilter == nil) {
                    selectedFilter = nil
                }

                ForEach(JobStatus.allCases, id: \.self) { status in
                    FilterChip(title: status.rawValue, isSelected: selectedFilter == status) {
                        selectedFilter = status
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(Color(.systemBackground))
    }

    private var jobsList: some View {
        List {
            ForEach(filteredJobs) { job in
                NavigationLink(destination: JobDetailView(job: job)) {
                    JobRowView(job: job)
                }
            }
            .onDelete(perform: deleteJobs)
        }
        .listStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)

            Text("No Jobs")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Tap + to create your first estimate")
                .foregroundStyle(.secondary)
        }
        .frame(maxHeight: .infinity)
    }

    private func deleteJobs(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(filteredJobs[index])
        }
    }
}

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(.medium)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.accentColor : Color(.systemGray5))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

struct JobRowView: View {
    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(job.name)
                    .font(.headline)

                Spacer()

                Text(job.status.rawValue)
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor.opacity(0.2))
                    .foregroundStyle(statusColor)
                    .clipShape(Capsule())
            }

            Text(job.address)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let estimate = job.estimate {
                Text("$\(estimate.calculatedPrice, specifier: "%.2f")")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.green)
            }
        }
        .padding(.vertical, 4)
    }

    private var statusColor: Color {
        switch job.status {
        case .estimate: return .blue
        case .scheduled: return .orange
        case .inProgress: return .purple
        case .complete: return .green
        }
    }
}
