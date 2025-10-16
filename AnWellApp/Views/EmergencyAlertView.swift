//
//  EmergencyAlertView.swift
//  AnWellApp
//
//  紧急警报页面 - 跌倒检测
//

import SwiftUI
import AVFoundation

struct EmergencyAlertView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var countdown = 10
    @State private var isFlashing = false
    @State private var timer: Timer?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // 全红背景，闪烁效果
            Color.red
                .opacity(isFlashing ? 1.0 : 0.8)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true), value: isFlashing)
            
            VStack(spacing: AppTheme.Spacing.extraLarge) {
                Spacer()
                
                // 警告图标
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 140))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                
                // 警告文本
                VStack(spacing: AppTheme.Spacing.medium) {
                    Text("检测到跌倒！")
                        .font(.system(size: 64, weight: .heavy))
                        .foregroundColor(.white)
                    
                    Text("您还好吗？")
                        .font(.system(size: 48, weight: .bold))
                        .foregroundColor(.white.opacity(0.9))
                }
                
                // 倒计时
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 12)
                        .frame(width: 200, height: 200)
                    
                    Circle()
                        .trim(from: 0, to: CGFloat(countdown) / 10.0)
                        .stroke(Color.white, lineWidth: 12)
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: countdown)
                    
                    Text("\(countdown)")
                        .font(.system(size: 88, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Text("将在 \(countdown) 秒后自动通知家人")
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.large)
                
                Spacer()
                
                // 操作按钮
                VStack(spacing: AppTheme.Spacing.medium) {
                    Button(action: {
                        cancelAlert()
                    }) {
                        HStack {
                            Text("✓")
                                .font(.system(size: 44))
                            Text("我没事")
                                .font(.system(size: 40, weight: .bold))
                        }
                    }
                    .buttonStyle(LargeButtonStyle(
                        backgroundColor: AppTheme.Colors.safeGreen,
                        foregroundColor: .white,
                        fontSize: 40
                    ))
                    
                    Button(action: {
                        callEmergency()
                    }) {
                        HStack {
                            Text("📞")
                                .font(.system(size: 44))
                            Text("呼叫 120")
                                .font(.system(size: 40, weight: .bold))
                        }
                    }
                    .buttonStyle(LargeButtonStyle(
                        backgroundColor: .white,
                        foregroundColor: .red,
                        fontSize: 40
                    ))
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                .padding(.bottom, AppTheme.Spacing.extraLarge)
            }
        }
        .onAppear {
            startEmergencyAlert()
        }
        .onDisappear {
            stopTimer()
        }
    }
    
    private func startEmergencyAlert() {
        isFlashing = true
        playEmergencySound()
        triggerStrongVibration()
        startCountdown()
    }
    
    private func startCountdown() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if countdown > 0 {
                countdown -= 1
                triggerVibration()
            } else {
                notifyEmergencyContacts()
                stopTimer()
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func cancelAlert() {
        viewModel.cancelEmergencyAlert()
        stopTimer()
        dismiss()
    }
    
    private func callEmergency() {
        // 拨打 120
        if let url = URL(string: "tel://120") {
            UIApplication.shared.open(url)
        }
        stopTimer()
    }
    
    private func notifyEmergencyContacts() {
        viewModel.notifyEmergencyContacts()
        // TODO: 发送位置信息给紧急联系人
        dismiss()
    }
    
    private func playEmergencySound() {
        AudioServicesPlaySystemSound(1011) // 紧急警报音
        
        // 持续播放
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if countdown > 0 {
                playEmergencySound()
            }
        }
    }
    
    private func triggerStrongVibration() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
    
    private func triggerVibration() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }
}

#Preview {
    EmergencyAlertView()
        .environmentObject(AppViewModel())
}

