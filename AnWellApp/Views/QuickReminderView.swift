//
//  QuickReminderView.swift
//  AnWellApp
//
//  快速添加提醒页面
//

import SwiftUI

struct QuickReminderView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedMember: FamilyMember?
    @State private var title = ""
    @State private var selectedTime = Date()
    @State private var selectedQuickTime: QuickTimeOption?
    
    enum QuickTimeOption: String, CaseIterable {
        case now = "立即"
        case in30min = "30分钟后"
        case in1hour = "1小时后"
        case in2hours = "2小时后"
        case tomorrow = "明天"
        
        func getDate() -> Date {
            let calendar = Calendar.current
            switch self {
            case .now:
                return Date()
            case .in30min:
                return calendar.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
            case .in1hour:
                return calendar.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
            case .in2hours:
                return calendar.date(byAdding: .hour, value: 2, to: Date()) ?? Date()
            case .tomorrow:
                return calendar.date(byAdding: .day, value: 1, to: Date()) ?? Date()
            }
        }
    }
    
    // 常用提醒模板
    let quickTemplates = [
        ("💊", "吃药", "记得按时服药"),
        ("🍽️", "吃饭", "该吃晚饭了"),
        ("🚶", "散步", "饭后散步时间"),
        ("📚", "学习", "学习时间到了"),
        ("🛏️", "睡觉", "该睡觉了"),
        ("🏃", "运动", "运动时间"),
        ("📞", "打电话", "给家人打电话"),
        ("💧", "喝水", "记得多喝水")
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.large) {
                        // 选择对象
                        memberSelectionSection
                        
                        // 快速模板
                        quickTemplatesSection
                        
                        // 自定义标题
                        customTitleSection
                        
                        // 快速时间选择
                        quickTimeSection
                        
                        // 保存按钮
                        saveButton
                    }
                    .padding(AppTheme.Spacing.medium)
                }
            }
            .navigationTitle("快速提醒")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.body)
                }
            }
        }
    }
    
    // 选择成员
    private var memberSelectionSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("提醒对象")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.small) {
                    ForEach(viewModel.familyMembers) { member in
                        QuickMemberButton(
                            member: member,
                            isSelected: selectedMember?.id == member.id,
                            action: {
                                selectedMember = member
                            }
                        )
                    }
                }
            }
        }
    }
    
    // 快速模板
    private var quickTemplatesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("常用提醒")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 120))], spacing: AppTheme.Spacing.small) {
                ForEach(quickTemplates, id: \.1) { template in
                    Button(action: {
                        title = template.1
                    }) {
                        VStack(spacing: 8) {
                            Text(template.0)
                                .font(.system(size: 40))
                            
                            Text(template.1)
                                .font(AppTheme.Fonts.body)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                                .multilineTextAlignment(.center)
                        }
                        .frame(height: 100)
                        .frame(maxWidth: .infinity)
                        .background(title == template.1 ? AppTheme.Colors.accentColor.opacity(0.3) : AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                        .cornerRadius(AppTheme.CornerRadius.small)
                    }
                }
            }
        }
    }
    
    // 自定义标题
    private var customTitleSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("提醒内容")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            TextField("输入提醒内容", text: $title)
                .font(AppTheme.Fonts.body)
                .padding(AppTheme.Spacing.medium)
                .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                .cornerRadius(AppTheme.CornerRadius.small)
        }
    }
    
    // 快速时间选择
    private var quickTimeSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("提醒时间")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            // 快速时间按钮
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: AppTheme.Spacing.small) {
                ForEach(QuickTimeOption.allCases, id: \.self) { option in
                    Button(action: {
                        selectedQuickTime = option
                        selectedTime = option.getDate()
                    }) {
                        Text(option.rawValue)
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                            .frame(height: 50)
                            .frame(maxWidth: .infinity)
                            .background(selectedQuickTime == option ? AppTheme.Colors.accentColor.opacity(0.3) : AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                            .cornerRadius(AppTheme.CornerRadius.small)
                    }
                }
            }
            
            // 自定义时间选择器
            VStack {
                Text("或自定义时间")
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                
                DatePicker("", selection: $selectedTime, displayedComponents: [.hourAndMinute])
                    .datePickerStyle(.wheel)
                    .labelsHidden()
                    .onChange(of: selectedTime) { _ in
                        selectedQuickTime = nil
                    }
            }
            .padding(.top, AppTheme.Spacing.small)
        }
    }
    
    // 保存按钮
    private var saveButton: some View {
        Button(action: saveQuickReminder) {
            Text("创建提醒")
        }
        .buttonStyle(LargeButtonStyle(
            backgroundColor: AppTheme.Colors.accentColor,
            foregroundColor: .white,
            fontSize: 32
        ))
        .disabled(selectedMember == nil || title.isEmpty)
        .opacity(selectedMember == nil || title.isEmpty ? 0.5 : 1.0)
    }
    
    private func saveQuickReminder() {
        guard let member = selectedMember else { return }
        
        let task = ReminderTask(
            targetMember: member.id,
            title: title,
            content: "",
            icon: quickTemplates.first { $0.1 == title }?.0 ?? "📋",
            time: selectedTime,
            recurrence: .once,
            notificationMethod: ReminderTask.NotificationMethod()
        )
        
        viewModel.addReminder(task)
        dismiss()
    }
}

// 快速成员按钮
struct QuickMemberButton: View {
    let member: FamilyMember
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(member.role.icon)
                    .font(.system(size: 32))
                
                Text(member.name)
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            }
            .frame(width: 80, height: 80)
            .background(isSelected ? AppTheme.Colors.accentColor.opacity(0.3) : AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
            .cornerRadius(AppTheme.CornerRadius.small)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.small)
                    .stroke(isSelected ? AppTheme.Colors.accentColor : Color.clear, lineWidth: 2)
            )
        }
    }
}

#Preview {
    QuickReminderView()
        .environmentObject(AppViewModel())
}
