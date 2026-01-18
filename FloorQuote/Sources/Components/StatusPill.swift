import SwiftUI

struct StatusPill: View {
    let status: JobStatus

    private var statusColor: Color {
        switch status {
        case .estimate:
            return .primaryBlue
        case .scheduled:
            return .warningAmber
        case .inProgress:
            return Color(hex: "#BF5AF2") // Purple
        case .complete:
            return .successGreen
        }
    }

    private var statusIcon: String {
        switch status {
        case .complete:
            return "checkmark"
        default:
            return "circle.fill"
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: statusIcon)
                .font(.system(size: 8, weight: .bold))

            Text(status.rawValue.uppercased())
                .font(Typography.badge)
                .kerning(0.5)
        }
        .foregroundStyle(statusColor)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(statusColor.opacity(0.2))
        .clipShape(Capsule())
    }
}
