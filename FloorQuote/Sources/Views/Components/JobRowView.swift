import SwiftUI

struct JobRowView: View {
    let job: Job

    private var statusColor: Color {
        switch job.status {
        case .estimate: return .blue
        case .scheduled: return .orange
        case .inProgress: return .yellow
        case .complete: return .green
        }
    }

    var body: some View {
        HStack(spacing: 12) {
            statusIndicator
            jobInfo
            Spacer()
            priceLabel
        }
        .padding(.vertical, 8)
    }

    private var statusIndicator: some View {
        Circle()
            .fill(statusColor)
            .frame(width: 10, height: 10)
    }

    private var jobInfo: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(job.name)
                .font(.headline)
                .lineLimit(1)

            Text(job.address)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(1)

            HStack(spacing: 8) {
                Label(job.status.rawValue, systemImage: job.status.icon)
                    .font(.caption)
                    .foregroundColor(.secondary)

                if let sqft = job.estimate?.sqft, sqft > 0 {
                    Text("•")
                        .foregroundColor(.secondary)
                    Text("\(Int(sqft)) sqft")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }

    private var priceLabel: some View {
        Group {
            if let price = job.estimate?.calculatedPrice, price > 0 {
                Text(price, format: .currency(code: "USD"))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.green)
            }
        }
    }
}

#Preview {
    let job = Job(name: "Smith Garage", address: "123 Main St, Austin TX")
    let estimate = Estimate(jobId: UUID(), sqft: 450, surfaceCondition: .clean, coatingType: .solid, coats: 2, coveBase: false)
    job.estimate = estimate

    return List {
        JobRowView(job: job)
    }
    .preferredColorScheme(.dark)
}
