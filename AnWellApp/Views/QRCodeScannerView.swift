import SwiftUI
import AVFoundation

struct QRCodeScannerView: View {
    let onResult: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var isScanning = true
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        ZStack {
            // 扫描器背景
            Color.black.ignoresSafeArea()
            
            // 扫描器视图
            QRCodeScannerRepresentable(
                isScanning: $isScanning,
                onResult: { result in
                    isScanning = false
                    onResult(result)
                    dismiss()
                }
            )
            .ignoresSafeArea()
            
            // 顶部控制栏
            VStack {
                HStack {
                    Button("取消") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(AppTheme.CornerRadius.small)
                    
                    Spacer()
                    
                    Text("扫描二维码")
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(AppTheme.CornerRadius.small)
                    
                    Spacer()
                    
                    Button("手电筒") {
                        toggleTorch()
                    }
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.black.opacity(0.5))
                    .cornerRadius(AppTheme.CornerRadius.small)
                }
                .padding(.horizontal, AppTheme.Spacing.medium)
                .padding(.top, AppTheme.Spacing.medium)
                
                Spacer()
            }
            
            // 扫描框
            VStack {
                Spacer()
                
                VStack(spacing: AppTheme.Spacing.medium) {
                    Text("将二维码放入框内")
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(AppTheme.CornerRadius.medium)
                    
                    // 扫描框
                    ZStack {
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                            .stroke(Color.white, lineWidth: 2)
                            .frame(width: 250, height: 250)
                        
                        // 四个角
                        VStack {
                            HStack {
                                CornerView()
                                Spacer()
                                CornerView()
                                    .rotationEffect(.degrees(90))
                            }
                            Spacer()
                            HStack {
                                CornerView()
                                    .rotationEffect(.degrees(-90))
                                Spacer()
                                CornerView()
                                    .rotationEffect(.degrees(180))
                            }
                        }
                        .frame(width: 250, height: 250)
                    }
                    
                    Text("支持添加朋友、加入群组等功能")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(AppTheme.CornerRadius.medium)
                }
                
                Spacer()
            }
        }
        .alert("扫描结果", isPresented: $showAlert) {
            Button("确定") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func toggleTorch() {
        guard let device = AVCaptureDevice.default(for: .video) else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = device.torchMode == .on ? .off : .on
            device.unlockForConfiguration()
        } catch {
            print("无法控制手电筒: \(error)")
        }
    }
}

struct CornerView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle()
                .fill(Color.white)
                .frame(width: 20, height: 3)
            Rectangle()
                .fill(Color.white)
                .frame(width: 3, height: 20)
        }
    }
}

struct QRCodeScannerRepresentable: UIViewRepresentable {
    @Binding var isScanning: Bool
    let onResult: (String) -> Void
    
    func makeUIView(context: Context) -> QRCodeScannerUIView {
        let scannerView = QRCodeScannerUIView()
        scannerView.delegate = context.coordinator
        return scannerView
    }
    
    func updateUIView(_ uiView: QRCodeScannerUIView, context: Context) {
        if isScanning {
            uiView.startScanning()
        } else {
            uiView.stopScanning()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, QRCodeScannerDelegate {
        let parent: QRCodeScannerRepresentable
        
        init(_ parent: QRCodeScannerRepresentable) {
            self.parent = parent
        }
        
        func qrCodeScanner(_ scanner: QRCodeScannerUIView, didScanResult result: String) {
            parent.onResult(result)
        }
    }
}

// 二维码扫描器类
class QRCodeScannerUIView: UIView {
    weak var delegate: QRCodeScannerDelegate?
    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupScanner()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupScanner()
    }
    
    private func setupScanner() {
        guard let videoCaptureDevice = AVCaptureDevice.default(for: .video) else { return }
        
        let videoInput: AVCaptureDeviceInput
        
        do {
            videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
        } catch {
            return
        }
        
        captureSession = AVCaptureSession()
        
        if captureSession?.canAddInput(videoInput) == true {
            captureSession?.addInput(videoInput)
        }
        
        let metadataOutput = AVCaptureMetadataOutput()
        
        if captureSession?.canAddOutput(metadataOutput) == true {
            captureSession?.addOutput(metadataOutput)
            
            metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
            metadataOutput.metadataObjectTypes = [.qr]
        }
        
        previewLayer = AVCaptureVideoPreviewLayer(session: captureSession!)
        previewLayer?.frame = layer.bounds
        previewLayer?.videoGravity = .resizeAspectFill
        layer.addSublayer(previewLayer!)
        
        startScanning()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = layer.bounds
    }
    
    func startScanning() {
        DispatchQueue.global(qos: .background).async { [weak self] in
            self?.captureSession?.startRunning()
        }
    }
    
    func stopScanning() {
        captureSession?.stopRunning()
    }
}

extension QRCodeScannerUIView: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        if let metadataObject = metadataObjects.first {
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            delegate?.qrCodeScanner(self, didScanResult: stringValue)
        }
    }
}

protocol QRCodeScannerDelegate: AnyObject {
    func qrCodeScanner(_ scanner: QRCodeScannerUIView, didScanResult result: String)
}

#Preview {
    QRCodeScannerView { result in
        print("扫描结果: \(result)")
    }
}
