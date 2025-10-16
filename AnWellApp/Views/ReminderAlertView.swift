//
//  ReminderAlertView.swift
//  AnWellApp
//
//  提醒触发界面 - 全屏高对比度显示
//

import SwiftUI
import AVFoundation

struct ReminderAlertView: View {
    @EnvironmentObject var viewModel: AppViewModel
    let task: ReminderTask
    @State private var isFlashing = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            // 高对比度背景（黄色警告色）
            AppTheme.Colors.warningYellow
                .opacity(isFlashing ? 1.0 : 0.8)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: isFlashing)
            
            VStack(spacing: AppTheme.Spacing.extraLarge) {
                Spacer()
                
                // 图标
                Text(task.icon)
                    .font(.system(size: 120))
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                
                // 提醒类型和对象
                if let member = viewModel.getFamilyMember(by: task.targetMember) {
                    HStack(spacing: AppTheme.Spacing.small) {
                        Text(member.role.icon)
                            .font(.system(size: 56))
                        
                        Text(member.name)
                            .font(AppTheme.Fonts.title)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                    }
                }
                
                // 提醒内容
                VStack(spacing: AppTheme.Spacing.small) {
                    Text(task.title)
                        .font(AppTheme.Fonts.largeTitle)
                        .fontWeight(.heavy)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                    
                    if !task.content.isEmpty {
                        Text(task.content)
                            .font(AppTheme.Fonts.title2)
                            .foregroundColor(.black.opacity(0.8))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, AppTheme.Spacing.large)
                    }
                }
                
                // 时间显示
                Text(timeString)
                    .font(AppTheme.Fonts.title)
                    .foregroundColor(.black.opacity(0.7))
                
                Spacer()
                
                // 操作按钮
                VStack(spacing: AppTheme.Spacing.medium) {
                    Button(action: {
                        confirmReminder()
                    }) {
                        HStack {
                            Text("✅")
                                .font(.system(size: 40))
                            Text("知道了")
                                .font(.system(size: 36, weight: .bold))
                        }
                    }
                    .buttonStyle(LargeButtonStyle(
                        backgroundColor: AppTheme.Colors.safeGreen,
                        foregroundColor: .white,
                        fontSize: 36
                    ))
                    
                    Button(action: {
                        callForHelp()
                    }) {
                        HStack {
                            Text("📞")
                                .font(.system(size: 40))
                            Text("求助家人")
                                .font(.system(size: 36, weight: .bold))
                        }
                    }
                    .buttonStyle(LargeButtonStyle(
                        backgroundColor: .blue,
                        foregroundColor: .white,
                        fontSize: 36
                    ))
                }
                .padding(.horizontal, AppTheme.Spacing.large)
                .padding(.bottom, AppTheme.Spacing.extraLarge)
            }
        }
        .onAppear {
            isFlashing = true
            playAlertSound()
            triggerVibration()
        }
    }
    
    private var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: task.time)
    }
    
    private func confirmReminder() {
        viewModel.completeTask(task)
        dismiss()
    }
    
    private func callForHelp() {
        // 通知家人
        viewModel.notifyEmergencyContacts()
        dismiss()
    }
    
    private func playAlertSound() {
        AudioServicesPlaySystemSound(1005) // 响亮的系统提示音
    }
    
    private func triggerVibration() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
        
        // 持续震动
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            generator.notificationOccurred(.warning)
        }
    }
}

#Preview {
    ReminderAlertView(task: ReminderTask.sampleTasks[0])
        .environmentObject(AppViewModel())
}

