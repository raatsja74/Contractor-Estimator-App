import SwiftUI

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0),
                            .init(color: .white.opacity(0.15), location: 0.3),
                            .init(color: .white.opacity(0.3), location: 0.5),
                            .init(color: .white.opacity(0.15), location: 0.7),
                            .init(color: .clear, location: 1)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 2)
                    .offset(x: -geometry.size.width + (geometry.size.width * 2 * phase))
                }
            )
            .mask(content)
            .onAppear {
                withAnimation(.linear(duration: 2.0).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

struct SkeletonView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.radiusMedium) {
            // Skeleton for Address/Name fields
            RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                .fill(Color.glassSurface)
                .frame(height: 54)
                .shimmer()
            
            RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                .fill(Color.glassSurface)
                .frame(height: 54)
                .shimmer()
            
            // Skeleton for Notes section
            VStack(alignment: .leading, spacing: Spacing.tight) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.glassSurface)
                    .frame(width: 60, height: 14)
                
                RoundedRectangle(cornerRadius: Spacing.radiusMedium)
                    .fill(Color.glassSurface)
                    .frame(height: 120)
                    .shimmer()
            }
        }
    }
}

#Preview {
    ZStack {
        Color.trueBlack.ignoresSafeArea()
        SkeletonView()
            .padding()
    }
}
