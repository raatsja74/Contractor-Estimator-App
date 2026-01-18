import SwiftUI
import SwiftData

enum JobFilter: String, CaseIterable {
    case all = "All"
    case active = "Active"
    case estimates = "Estimates"
    case completed = "Completed"

    func matches(_ job: Job) -> Bool {
        switch self {
        case .all:
            return true
        case .active:
            return job.status == .scheduled || job.status == .inProgress
        case .estimates:
            return job.status == .estimate
        case .completed:
            return job.status == .complete
        }
    }
}

struct JobListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Job.createdAt, order: .reverse) private var jobs: [Job]
    @State private var selectedFilter: JobFilter = .all
    @State private var showingNewEstimate = false
    @State private var searchText = ""

    private var filteredJobs: [Job] {
        jobs.filter { job in
            let matchesFilter = selectedFilter.matches(job)
            let matchesSearch = searchText.isEmpty ||
                job.name.localizedCaseInsensitiveContains(searchText) ||
                job.address.localizedCaseInsensitiveContains(searchText)
            return matchesFilter && matchesSearch
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                filterPicker
                jobList
            }
            .navigationTitle("Jobs")
            .searchable(text: $searchText, prompt: "Search jobs...")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingNewEstimate = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingNewEstimate) {
                NewEstimateView()
            }
        }
    }

    private var filterPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(JobFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        count: jobs.filter { filter.matches($0) }.count,
                        isSelected: selectedFilter == filter
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(Color(.systemBackground))
    }

    private var jobList: some View {
        List {
            if filteredJobs.isEmpty {
                emptyState
            } else {
                ForEach(filteredJobs) { job in
                    NavigationLink(destination: JobDetailView(job: job)) {
                        JobRowView(job: job)
                    }
                    .listRowBackground(Color(.secondarySystemBackground))
                }
                .onDelete(perform: deleteJobs)
            }
        }
        .listStyle(.plain)
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Jobs", systemImage: "folder")
        } description: {
            Text(selectedFilter == .all ? "Tap + to create your first estimate" : "No jobs match this filter")
        }
        .listRowBackground(Color.clear)
    }

    private func deleteJobs(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(filteredJobs[index])
            }
        }
    }
}

#Preview {
    JobListView()
        .modelContainer(for: [Job.self, Estimate.self, Photo.self], inMemory: true)
}
