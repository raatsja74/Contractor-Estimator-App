import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    var isDisabled: Bool = false
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            HapticFeedback.selection.trigger()
            action()
        }) {
            Text(title)
                .font(Typography.body)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(isDisabled ? Color.primaryBlue.opacity(0.4) : Color.primaryBlue)
                .clipShape(RoundedRectangle(cornerRadius: Spacing.radiusLarge))
                .shadow(
                    color: isDisabled ? .clear : Color.primaryBlue.opacity(0.32),
                    radius: 12,
                    x: 0,
                    y: 4
                )
        }
        .scaleEffect(isPressed ? 0.96 : 1.0)
        .animation(Animations.buttonPress, value: isPressed)
        .disabled(isDisabled)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
