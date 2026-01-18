import SwiftUI

struct FloatingActionButton: View {
    let action: () -> Void
    @State private var isPressed = false
    @State private var rotation: Double = 0

    var body: some View {
        Button(action: {
            HapticFeedback.success.trigger()
            withAnimation(Animations.buttonPress) {
                rotation += 90
            }
            action()
        }) {
            Image(systemName: "plus")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 64, height: 64)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "#0A84FF"), Color(hex: "#0066CC")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.4), radius: 24, x: 0, y: 8)
                .rotationEffect(.degrees(rotation))
        }
        .scaleEffect(isPressed ? 0.92 : 1.0)
        .animation(Animations.buttonPress, value: isPressed)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}
