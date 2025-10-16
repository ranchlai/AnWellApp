import SwiftUI
import CoreNFC

struct NFCReaderView: View {
    let onResult: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var isScanning = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var nfcReader: NFCReader?
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppTheme.Spacing.large) {
                // 头部
                VStack(spacing: AppTheme.Spacing.medium) {
                    Image(systemName: "wave.3.right")
                        .font(.system(size: 60))
                        .foregroundColor(AppTheme.Colors.accentColor)
                    
                    Text("NFC碰一碰")
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(AppTheme.Colors.primaryText)
                    
                    Text("将手机靠近朋友的设备进行连接")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, AppTheme.Spacing.large)
                
                // 状态显示
                VStack(spacing: AppTheme.Spacing.medium) {
                    if isScanning {
                        VStack(spacing: AppTheme.Spacing.small) {
                            ProgressView()
                                .scaleEffect(1.2)
                                .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.Colors.accentColor))
                            
                            Text("正在扫描...")
                                .font(AppTheme.Fonts.title2)
                                .foregroundColor(AppTheme.Colors.primaryText)
                            
                            Text("请将手机靠近朋友的设备")
                                .font(AppTheme.Fonts.caption)
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                        .padding(AppTheme.Spacing.large)
                        .background(AppTheme.Colors.accentColor.opacity(0.1))
                        .cornerRadius(AppTheme.CornerRadius.medium)
                    } else {
                        VStack(spacing: AppTheme.Spacing.small) {
                            Image(systemName: "iphone.radiowaves.left.and.right")
                                .font(.system(size: 40))
                                .foregroundColor(AppTheme.Colors.secondaryText)
                            
                            Text("准备扫描")
                                .font(AppTheme.Fonts.title3)
                                .foregroundColor(AppTheme.Colors.textPrimary)
                            
                            Text("点击开始扫描按钮开始")
                                .font(AppTheme.Fonts.caption)
                                .foregroundColor(AppTheme.Colors.secondaryText)
                        }
                        .padding(AppTheme.Spacing.large)
                        .background(AppTheme.Colors.backgroundSecondary)
                        .cornerRadius(AppTheme.CornerRadius.medium)
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                
                // 使用说明
                VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                    Text("使用说明")
                        .font(AppTheme.Fonts.title3)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    
                    VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                        InstructionRow(icon: "1.circle.fill", text: "确保两台设备都支持NFC功能")
                        InstructionRow(icon: "2.circle.fill", text: "将手机背面靠近朋友的设备")
                        InstructionRow(icon: "3.circle.fill", text: "保持距离在4厘米以内")
                        InstructionRow(icon: "4.circle.fill", text: "等待连接成功提示")
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                
                Spacer()
                
                // 底部按钮
                VStack(spacing: AppTheme.Spacing.medium) {
                    if !isScanning {
                        Button(action: startNFCScanning) {
                            HStack {
                                Image(systemName: "wave.3.right")
                                Text("开始扫描")
                            }
                            .font(AppTheme.Fonts.title3)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(AppTheme.Colors.accent)
                            .cornerRadius(AppTheme.CornerRadius.medium)
                        }
                    } else {
                        Button(action: stopNFCScanning) {
                            HStack {
                                Image(systemName: "stop.circle")
                                Text("停止扫描")
                            }
                            .font(AppTheme.Fonts.title3)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(AppTheme.Colors.error)
                            .cornerRadius(AppTheme.CornerRadius.medium)
                        }
                    }
                    
                    Button("取消") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.title3)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                .padding(.bottom, AppTheme.Spacing.large)
            }
            .background(AppTheme.Colors.background(isDark: false))
            .navigationBarHidden(true)
        }
        .alert("NFC扫描", isPresented: $showAlert) {
            Button("确定") { }
        } message: {
            Text(alertMessage)
        }
        .onAppear {
            checkNFCSupport()
        }
    }
    
    private func checkNFCSupport() {
        guard NFCNDEFReaderSession.readingAvailable else {
            alertMessage = "此设备不支持NFC功能"
            showAlert = true
            return
        }
    }
    
    private func startNFCScanning() {
        isScanning = true
        nfcReader = NFCReader { [self] result in
            DispatchQueue.main.async {
                isScanning = false
                switch result {
                case .success(let data):
                    onResult(data)
                    dismiss()
                case .failure(let error):
                    alertMessage = "扫描失败: \(error.localizedDescription)"
                    showAlert = true
                }
            }
        }
        nfcReader?.startScanning()
    }
    
    private func stopNFCScanning() {
        isScanning = false
        nfcReader?.stopScanning()
    }
}

struct InstructionRow: View {
    let icon: String
    let text: String
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.small) {
            Image(systemName: icon)
                .foregroundColor(AppTheme.Colors.accentColor)
                .frame(width: 20)
            
            Text(text)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(AppTheme.Colors.secondaryText)
            
            Spacer()
        }
    }
}

// NFC读取器类
class NFCReader: NSObject, NFCNDEFReaderSessionDelegate {
    private var session: NFCNDEFReaderSession?
    private let completion: (Result<String, Error>) -> Void
    
    init(completion: @escaping (Result<String, Error>) -> Void) {
        self.completion = completion
        super.init()
    }
    
    func startScanning() {
        session = NFCNDEFReaderSession(delegate: self, queue: nil, invalidateAfterFirstRead: true)
        session?.alertMessage = "将手机靠近朋友的设备"
        session?.begin()
    }
    
    func stopScanning() {
        session?.invalidate()
        session = nil
    }
    
    // MARK: - NFCNDEFReaderSessionDelegate
    
    func readerSession(_ session: NFCNDEFReaderSession, didInvalidateWithError error: Error) {
        if let nfcError = error as? NFCReaderError {
            switch nfcError.code {
            case .readerSessionInvalidationErrorUserCanceled:
                completion(.failure(NFCError.userCancelled))
            case .readerSessionInvalidationErrorSessionTimeout:
                completion(.failure(NFCError.timeout))
            default:
                completion(.failure(NFCError.unknown))
            }
        } else {
            completion(.failure(error))
        }
    }
    
    func readerSession(_ session: NFCNDEFReaderSession, didDetectNDEFs messages: [NFCNDEFMessage]) {
        guard let message = messages.first,
              let payload = message.records.first?.payload else {
            completion(.failure(NFCError.noData))
            return
        }
        
        if let dataString = String(data: payload, encoding: .utf8) {
            completion(.success(dataString))
        } else {
            completion(.failure(NFCError.invalidData))
        }
    }
}

enum NFCError: Error, LocalizedError {
    case userCancelled
    case timeout
    case noData
    case invalidData
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .userCancelled:
            return "用户取消了扫描"
        case .timeout:
            return "扫描超时"
        case .noData:
            return "未检测到数据"
        case .invalidData:
            return "数据格式无效"
        case .unknown:
            return "未知错误"
        }
    }
}

#Preview {
    NFCReaderView { result in
        print("NFC结果: \(result)")
    }
}
