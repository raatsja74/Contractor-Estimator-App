import AVFoundation
import UIKit

class CameraService: NSObject, ObservableObject {
    @Published var session = AVCaptureSession()
    @Published var photo: UIImage?
    @Published var isCameraAuthorized = false
    
    private let output = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.contractorestimator.camera")
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    func checkPermissions() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isCameraAuthorized = true
            setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { authorized in
                if authorized {
                    DispatchQueue.main.async {
                        self.isCameraAuthorized = true
                        self.setupSession()
                    }
                }
            }
        default:
            isCameraAuthorized = false
        }
    }
    
    func setupSession() {
        sessionQueue.async {
            self.session.beginConfiguration()
            
            guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else { return }
            
            do {
                let input = try AVCaptureDeviceInput(device: device)
                if self.session.canAddInput(input) {
                    self.session.addInput(input)
                }
                
                if self.session.canAddOutput(self.output) {
                    self.session.addOutput(self.output)
                }
                
                self.session.commitConfiguration()
                self.session.startRunning()
            } catch {
                print("Camera Setup Error: \(error.localizedDescription)")
            }
        }
    }
    
    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        output.capturePhoto(with: settings, delegate: self)
    }
}

extension CameraService: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            print("Capture Error: \(error.localizedDescription)")
            return
        }
        
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else { return }
        
        DispatchQueue.main.async {
            self.photo = image
            self.session.stopRunning()
        }
    }
}
