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
            ZStack(alignment: .bottomTrailing) {
                VStack(spacing: 0) {
                    filterBar

                    if filteredJobs.isEmpty {
                        emptyState
                    } else {
                        jobsList
                    }
                }
                .navigationTitle("Jobs")
                .navigationBarTitleDisplayMode(.large)

                // Floating Action Button
                FloatingActionButton {
                    showingNewEstimate = true
                }
                .padding(Spacing.loose)
            }
            .background(Color.trueBlack)
            .sheet(isPresented: $showingNewEstimate) {
                NewEstimateView()
            }
        }
        .preferredColorScheme(.dark)
    }

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.radiusMedium) {
                FilterChip(title: "All", isSelected: selectedFilter == nil) {
                    HapticFeedback.selection.trigger()
                    withAnimation(Animations.spring) {
                        selectedFilter = nil
                    }
                }

                ForEach(JobStatus.allCases, id: \.self) { status in
                    FilterChip(title: status.rawValue, isSelected: selectedFilter == status) {
                        HapticFeedback.selection.trigger()
                        withAnimation(Animations.spring) {
                            selectedFilter = status
                        }
                    }
                }
            }
            .padding(.horizontal, Spacing.base)
            .padding(.vertical, Spacing.radiusMedium)
        }
        .background(Color.surface)
    }

    private var jobsList: some View {
        ScrollView {
            LazyVStack(spacing: Spacing.radiusMedium) {
                ForEach(filteredJobs) { job in
                    NavigationLink(destination: JobDetailView(job: job)) {
                        JobCard(job: job)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(Spacing.base)
            .padding(.bottom, 100) // Space for FAB
        }
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.base) {
            Image(systemName: "camera.fill")
                .font(.system(size: 60))
                .foregroundStyle(Color.textTertiary)
                .padding(.bottom, Spacing.tight)

            Text("No Jobs")
                .font(Typography.screenTitle)
                .foregroundStyle(Color.textPrimary)

            Text("Tap + to snap your first estimate")
                .font(Typography.body)
                .foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.trueBlack)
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
    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(Typography.caption)
                .fontWeight(.medium)
                .padding(.horizontal, Spacing.base)
                .padding(.vertical, Spacing.tight)
                .background(isSelected ? Color.primaryBlue : Color(hex: "#2C2C2E"))
                .foregroundStyle(isSelected ? .white : Color.textSecondary)
                .clipShape(Capsule())
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(Animations.buttonPress, value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
