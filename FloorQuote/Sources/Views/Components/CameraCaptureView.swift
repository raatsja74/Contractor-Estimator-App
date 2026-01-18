import SwiftUI
import AVFoundation

struct CameraCaptureView: View {
    @StateObject private var camera = CameraService()
    @Binding var capturedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            CameraPreviewHolder(session: camera.session)
                .ignoresSafeArea()
            
            // Corner Markers
            cornerMarkers
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .font(.title2)
                            .foregroundStyle(.white)
                            .padding(12)
                            .background(.black.opacity(0.3))
                            .clipShape(Circle())
                    }
                    Spacer()
                }
                .padding()
                
                Spacer()
                
                // Capture Controls
                HStack(spacing: Spacing.xLoose) {
                    // Small Library Shortcut (Placeholder emoji/image)
                    Circle()
                        .fill(.white.opacity(0.2))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: "photo").foregroundStyle(.white))
                    
                    // Main Capture Button
                    Button(action: {
                        HapticFeedback.selection.trigger()
                        camera.capturePhoto()
                    }) {
                        ZStack {
                            Circle()
                                .fill(.white)
                                .frame(width: 80, height: 80)
                            Circle()
                                .stroke(.white, lineWidth: 3)
                                .frame(width: 92, height: 92)
                        }
                    }
                    
                    // Empty spacer to balance
                    Spacer().frame(width: 44)
                }
                .padding(.bottom, 40)
            }
        }
        .background(Color.trueBlack)
        .onChange(of: camera.photo) { _, newPhoto in
            if let newPhoto {
                capturedImage = newPhoto
                dismiss()
            }
        }
    }
    
    private var cornerMarkers: some View {
        GeometryReader { geo in
            let size: CGFloat = 40
            let thickness: CGFloat = 3
            let padding: CGFloat = 40
            
            ZStack {
                // Top Left
                marker(alignment: .topLeading, geo: geo, size: size, thickness: thickness, padding: padding)
                // Top Right
                marker(alignment: .topTrailing, geo: geo, size: size, thickness: thickness, padding: padding)
                // Bottom Left
                marker(alignment: .bottomLeading, geo: geo, size: size, thickness: thickness, padding: padding)
                // Bottom Right
                marker(alignment: .bottomTrailing, geo: geo, size: size, thickness: thickness, padding: padding)
            }
        }
    }
    
    @ViewBuilder
    private func marker(alignment: Alignment, geo: GeometryProxy, size: CGFloat, thickness: CGFloat, padding: CGFloat) -> some View {
        let isTop = alignment == .topLeading || alignment == .topTrailing
        let isLeft = alignment == .topLeading || alignment == .bottomLeading
        
        Path { path in
            if isTop {
                path.move(to: CGPoint(x: isLeft ? padding : geo.size.width - padding - size, y: padding))
                path.addLine(to: CGPoint(x: isLeft ? padding + size : geo.size.width - padding, y: padding))
                path.move(to: CGPoint(x: isLeft ? padding : geo.size.width - padding, y: padding))
                path.addLine(to: CGPoint(x: isLeft ? padding : geo.size.width - padding, y: padding + size))
            } else {
                path.move(to: CGPoint(x: isLeft ? padding : geo.size.width - padding - size, y: geo.size.height - padding))
                path.addLine(to: CGPoint(x: isLeft ? padding + size : geo.size.width - padding, y: geo.size.height - padding))
                path.move(to: CGPoint(x: isLeft ? padding : geo.size.width - padding, y: geo.size.height - padding))
                path.addLine(to: CGPoint(x: isLeft ? padding : geo.size.width - padding, y: geo.size.height - padding - size))
            }
        }
        .stroke(Color.primaryBlue, lineWidth: thickness)
    }
}

struct CameraPreviewHolder: UIViewRepresentable {
    let session: AVCaptureSession
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: UIScreen.main.bounds)
        let previewLayer = AVCaptureVideoPreviewLayer(session: session)
        previewLayer.frame = view.frame
        previewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(previewLayer)
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {}
}

#Preview {
    CameraCaptureView(capturedImage: .constant(nil))
}
