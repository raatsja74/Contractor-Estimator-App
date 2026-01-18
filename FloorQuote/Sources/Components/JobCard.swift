import SwiftUI

struct JobCard: View {
    let job: Job
    @State private var isPressed = false

    var body: some View {
        HStack(spacing: Spacing.base) {
            // Thumbnail placeholder
            RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                .fill(Color.glassSurface)
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(Color.textTertiary)
                )

            // Job info
            VStack(alignment: .leading, spacing: 6) {
                Text(job.name)
                    .font(Typography.body)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color.textPrimary)

                Text(job.address)
                    .font(.system(size: 15))
                    .foregroundStyle(Color.textSecondary)

                HStack {
                    StatusPill(status: job.status)

                    Spacer()

                    if let estimate = job.estimate {
                        Text("$\(estimate.calculatedPrice, specifier: "%.2f")")
                            .font(Typography.priceMono)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.successGreen)
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(Spacing.base)
        .background(Color(hex: "#1C1C1E"))
        .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusLarge))
        .overlay(
            RoundedRectangle(cornerRadius: Spacing.radiusLarge)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(Animations.cardTap, value: isPressed)
    }
}
