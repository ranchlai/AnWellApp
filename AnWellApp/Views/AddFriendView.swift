import SwiftUI

struct AddFriendView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var selectedMethod: AddMethod = .qrCode
    @State private var shareCode: String = ""
    @State private var phoneNumber: String = ""
    @State private var email: String = ""
    @State private var showQRScanner = false
    @State private var showNFCReader = false
    @State private var showShareCode = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    enum AddMethod: String, CaseIterable {
        case qrCode = "扫码添加"
        case nfc = "NFC碰一碰"
        case shareCode = "分享码"
        case phoneNumber = "手机号"
        case email = "邮箱"
        
        var icon: String {
            switch self {
            case .qrCode: return "qrcode.viewfinder"
            case .nfc: return "wave.3.right"
            case .shareCode: return "number"
            case .phoneNumber: return "phone"
            case .email: return "envelope"
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 头部
                VStack(spacing: AppTheme.Spacing.medium) {
                    Text("添加朋友")
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(AppTheme.Colors.primaryText)
                    
                    Text("选择一种方式添加朋友到家庭")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, AppTheme.Spacing.large)
                .padding(.horizontal, AppTheme.Spacing.large)
                
                // 添加方式选择
                VStack(spacing: AppTheme.Spacing.medium) {
                    ForEach(AddMethod.allCases, id: \.self) { method in
                        AddMethodCard(
                            method: method,
                            isSelected: selectedMethod == method,
                            action: {
                                selectedMethod = method
                                handleMethodSelection(method)
                            }
                        )
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                .padding(.top, AppTheme.Spacing.large)
                
                Spacer()
                
                // 底部按钮
                VStack(spacing: AppTheme.Spacing.medium) {
                    if selectedMethod == .shareCode {
                        Button(action: {
                            if !shareCode.isEmpty {
                                addFriendByShareCode()
                            }
                        }) {
                            HStack {
                                Image(systemName: "person.badge.plus")
                                Text("添加朋友")
                            }
                            .font(AppTheme.Fonts.title2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(shareCode.isEmpty ? AppTheme.Colors.backgroundSecondary : AppTheme.Colors.accent)
                            .cornerRadius(AppTheme.CornerRadius.medium)
                        }
                        .disabled(shareCode.isEmpty)
                    } else if selectedMethod == .phoneNumber {
                        Button(action: {
                            if !phoneNumber.isEmpty {
                                addFriendByPhoneNumber()
                            }
                        }) {
                            HStack {
                                Image(systemName: "person.badge.plus")
                                Text("发送邀请")
                            }
                            .font(AppTheme.Fonts.title2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(phoneNumber.isEmpty ? AppTheme.Colors.backgroundSecondary : AppTheme.Colors.accent)
                            .cornerRadius(AppTheme.CornerRadius.medium)
                        }
                        .disabled(phoneNumber.isEmpty)
                    } else if selectedMethod == .email {
                        Button(action: {
                            if !email.isEmpty {
                                addFriendByEmail()
                            }
                        }) {
                            HStack {
                                Image(systemName: "person.badge.plus")
                                Text("发送邀请")
                            }
                            .font(AppTheme.Fonts.title2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(email.isEmpty ? AppTheme.Colors.backgroundSecondary : AppTheme.Colors.accent)
                            .cornerRadius(AppTheme.CornerRadius.medium)
                        }
                        .disabled(email.isEmpty)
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
        .sheet(isPresented: $showQRScanner) {
            QRCodeScannerView { result in
                handleQRCodeResult(result)
            }
        }
        .sheet(isPresented: $showNFCReader) {
            NFCReaderView { result in
                handleNFCResult(result)
            }
        }
        .sheet(isPresented: $showShareCode) {
            ShareCodeView()
        }
        .alert("提示", isPresented: $showAlert) {
            Button("确定") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func handleMethodSelection(_ method: AddMethod) {
        switch method {
        case .qrCode:
            showQRScanner = true
        case .nfc:
            showNFCReader = true
        case .shareCode:
            break // 显示输入框
        case .phoneNumber:
            break // 显示输入框
        case .email:
            break // 显示输入框
        }
    }
    
    private func handleQRCodeResult(_ result: String) {
        let (isValid, userInfo) = viewModel.parseQRCodeData(result)
        if isValid, let info = userInfo {
            if let name = info["name"] as? String {
                alertMessage = "成功扫描到 \(name) 的邀请码"
                showAlert = true
                // 这里可以自动添加朋友
            }
        } else {
            alertMessage = "无效的二维码"
            showAlert = true
        }
    }
    
    private func handleNFCResult(_ result: String) {
        alertMessage = "NFC读取成功: \(result)"
        showAlert = true
        // 处理NFC数据
    }
    
    private func addFriendByShareCode() {
        let success = viewModel.addFriendByShareCode(shareCode)
        if success {
            alertMessage = "成功添加朋友"
            showAlert = true
            dismiss()
        } else {
            alertMessage = "分享码无效或已过期"
            showAlert = true
        }
    }
    
    private func addFriendByPhoneNumber() {
        let invitation = viewModel.createFriendInvitation(type: .phoneNumber, inviteeInfo: phoneNumber)
        alertMessage = "邀请已发送到 \(phoneNumber)"
        showAlert = true
        dismiss()
    }
    
    private func addFriendByEmail() {
        let invitation = viewModel.createFriendInvitation(type: .email, inviteeInfo: email)
        alertMessage = "邀请已发送到 \(email)"
        showAlert = true
        dismiss()
    }
}

struct AddMethodCard: View {
    let method: AddFriendView.AddMethod
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.medium) {
                Image(systemName: method.icon)
                    .font(.title2)
                    .foregroundColor(isSelected ? AppTheme.Colors.accentColor : AppTheme.Colors.secondaryText)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(method.rawValue)
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(AppTheme.Colors.primaryText)
                    
                    Text(methodDescription)
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(AppTheme.Colors.accentColor)
                }
            }
            .padding(AppTheme.Spacing.medium)
            .background(isSelected ? AppTheme.Colors.accentColor.opacity(0.1) : AppTheme.Colors.backgroundSecondary)
            .cornerRadius(AppTheme.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .stroke(isSelected ? AppTheme.Colors.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var methodDescription: String {
        switch method {
        case .qrCode: return "扫描朋友的二维码"
        case .nfc: return "将手机靠近朋友的设备"
        case .shareCode: return "输入朋友的分享码"
        case .phoneNumber: return "通过手机号发送邀请"
        case .email: return "通过邮箱发送邀请"
        }
    }
}

struct ShareCodeView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var shareCode: String = ""
    
    var body: some View {
        NavigationView {
            VStack(spacing: AppTheme.Spacing.large) {
                VStack(spacing: AppTheme.Spacing.medium) {
                    Text("输入分享码")
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(AppTheme.Colors.primaryText)
                    
                    Text("请输入朋友提供的8位分享码")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.secondaryText)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, AppTheme.Spacing.large)
                
                VStack(spacing: AppTheme.Spacing.medium) {
                    TextField("输入分享码", text: $shareCode)
                        .font(AppTheme.Fonts.title2)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .textCase(.uppercase)
                        .autocapitalization(.allCharacters)
                        .disableAutocorrection(true)
                        .onChange(of: shareCode) { newValue in
                            if newValue.count > 8 {
                                shareCode = String(newValue.prefix(8))
                            }
                        }
                    
                    if !shareCode.isEmpty {
                        Button(action: {
                            let success = viewModel.addFriendByShareCode(shareCode)
                            if success {
                                dismiss()
                            }
                        }) {
                            Text("添加朋友")
                                .font(AppTheme.Fonts.title2)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(AppTheme.Colors.accentColor)
                                .cornerRadius(AppTheme.CornerRadius.medium)
                        }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                
                Spacer()
            }
            .background(AppTheme.Colors.background(isDark: false))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    AddFriendView()
        .environmentObject(AppViewModel())
}
