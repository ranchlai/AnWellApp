import SwiftUI

struct MyQRCodeView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var qrCodeImage: UIImage?
    @State private var showShareSheet = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppTheme.Spacing.large) {
                // 头部信息
                VStack(spacing: AppTheme.Spacing.medium) {
                    if let user = viewModel.currentUser {
                        Text(user.avatar)
                            .font(.system(size: 60))
                        
                        Text(user.name)
                            .font(AppTheme.Fonts.title2)
                            .foregroundColor(AppTheme.Colors.primaryText)
                        
                        Text(user.role.rawValue)
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.secondaryText)
                    }
                }
                .padding(.top, AppTheme.Spacing.large)
                
                // 二维码显示区域
                VStack(spacing: AppTheme.Spacing.medium) {
                    if let qrImage = qrCodeImage {
                        Image(uiImage: qrImage)
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 200, height: 200)
                            .background(Color.white)
                            .cornerRadius(AppTheme.CornerRadius.medium)
                            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
                    } else {
                        RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                            .fill(AppTheme.Colors.backgroundSecondary)
                            .frame(width: 200, height: 200)
                            .overlay(
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.Colors.accent))
                            )
                    }
                    
                    Text("我的二维码")
                        .font(AppTheme.Fonts.title3)
                        .foregroundColor(AppTheme.Colors.primaryText)
                    
                    Text("朋友可以扫描此二维码添加我为好友")
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                
                // 分享码显示
                if let profile = viewModel.userProfile {
                    VStack(spacing: AppTheme.Spacing.small) {
                        Text("我的分享码")
                            .font(AppTheme.Fonts.title3)
                            .foregroundColor(AppTheme.Colors.primaryText)
                        
                        HStack(spacing: AppTheme.Spacing.small) {
                            Text(profile.shareCode)
                                .font(.system(size: 24, weight: .bold, design: .monospaced))
                                .foregroundColor(AppTheme.Colors.accentColor)
                                .padding(.horizontal, AppTheme.Spacing.medium)
                                .padding(.vertical, AppTheme.Spacing.small)
                                .background(AppTheme.Colors.accentColor.opacity(0.1))
                                .cornerRadius(AppTheme.CornerRadius.small)
                            
                            Button(action: copyShareCode) {
                                Image(systemName: "doc.on.doc")
                                    .foregroundColor(AppTheme.Colors.accentColor)
                            }
                        }
                        
                        Text("朋友可以输入此分享码添加我")
                            .font(AppTheme.Fonts.caption)
                            .foregroundColor(AppTheme.Colors.secondaryText)
                    }
                    .padding(.horizontal, AppTheme.Spacing.large)
                }
                
                Spacer()
                
                // 底部按钮
                VStack(spacing: AppTheme.Spacing.medium) {
                    Button(action: {
                        showShareSheet = true
                    }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("分享二维码")
                        }
                        .font(AppTheme.Fonts.title3)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(AppTheme.Colors.accentColor)
                        .cornerRadius(AppTheme.CornerRadius.medium)
                    }
                    
                    Button("关闭") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.title3)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                .padding(.bottom, AppTheme.Spacing.large)
            }
            .background(AppTheme.Colors.background(isDark: false))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("刷新") {
                        generateQRCode()
                    }
                }
            }
        }
        .onAppear {
            generateQRCode()
        }
        .sheet(isPresented: $showShareSheet) {
            if let qrImage = qrCodeImage {
                ShareSheet(items: [qrImage])
            }
        }
        .alert("提示", isPresented: $showAlert) {
            Button("确定") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func generateQRCode() {
        guard let qrData = viewModel.generateQRCodeData() else {
            alertMessage = "无法生成二维码数据"
            showAlert = true
            return
        }
        
        // 这里应该使用二维码生成库，比如SwiftUI-QRCode
        // 为了演示，我们创建一个简单的占位符
        qrCodeImage = createPlaceholderQRCode()
    }
    
    private func createPlaceholderQRCode() -> UIImage? {
        let size = CGSize(width: 200, height: 200)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            // 白色背景
            UIColor.white.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            // 黑色边框
            UIColor.black.setStroke()
            let borderRect = CGRect(origin: .zero, size: size).insetBy(dx: 10, dy: 10)
            context.stroke(borderRect)
            
            // 模拟二维码图案
            UIColor.black.setFill()
            let cellSize: CGFloat = 8
            let margin: CGFloat = 20
            
            for row in 0..<20 {
                for col in 0..<20 {
                    if (row + col) % 3 == 0 || (row * col) % 7 == 0 {
                        let rect = CGRect(
                            x: margin + CGFloat(col) * cellSize,
                            y: margin + CGFloat(row) * cellSize,
                            width: cellSize,
                            height: cellSize
                        )
                        context.fill(rect)
                    }
                }
            }
            
            // 添加文字
            let text = "我的二维码"
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .foregroundColor: UIColor.black
            ]
            let textSize = text.size(withAttributes: attributes)
            let textRect = CGRect(
                x: (size.width - textSize.width) / 2,
                y: size.height - 30,
                width: textSize.width,
                height: textSize.height
            )
            text.draw(in: textRect, withAttributes: attributes)
        }
    }
    
    private func copyShareCode() {
        if let profile = viewModel.userProfile {
            UIPasteboard.general.string = profile.shareCode
            alertMessage = "分享码已复制到剪贴板"
            showAlert = true
        }
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    MyQRCodeView()
        .environmentObject(AppViewModel())
}
