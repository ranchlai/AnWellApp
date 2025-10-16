//
//  AddReminderView.swift
//  AnWellApp
//
//  添加提醒页面
//

import SwiftUI

struct AddReminderView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedMember: FamilyMember?
    @State private var title = ""
    @State private var content = ""
    @State private var selectedIcon = "📋"
    @State private var selectedTime = Date()
    @State private var recurrenceType: RecurrenceSelection = .once
    @State private var selectedWeekday = 1
    @State private var pushEnabled = true
    @State private var soundEnabled = true
    @State private var vibrateEnabled = true
    
    let icons = ["💊", "✏️", "🎹", "🚶", "🍽️", "📚", "🏃", "🎨", "🛏️", "🧘", "📺", "🎮"]
    
    enum RecurrenceSelection {
        case once
        case daily
        case weekly
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.large) {
                        // 选择对象
                        memberSelectionSection
                        
                        // 图标选择
                        iconSelectionSection
                        
                        // 标题输入
                        titleInputSection
                        
                        // 内容输入
                        contentInputSection
                        
                        // 时间选择
                        timeSelectionSection
                        
                        // 重复类型
                        recurrenceSection
                        
                        // 提醒方式
                        notificationMethodSection
                        
                        // 保存按钮
                        saveButton
                    }
                    .padding(AppTheme.Spacing.medium)
                }
            }
            .navigationTitle("添加提醒")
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
                        MemberButton(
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
    
    // 图标选择
    private var iconSelectionSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("选择图标")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: AppTheme.Spacing.small) {
                ForEach(icons, id: \.self) { icon in
                    Button(action: {
                        selectedIcon = icon
                    }) {
                        Text(icon)
                            .font(.system(size: 40))
                            .frame(width: 60, height: 60)
                            .background(selectedIcon == icon ? AppTheme.Colors.accentColor.opacity(0.3) : AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                            .cornerRadius(AppTheme.CornerRadius.small)
                    }
                }
            }
        }
    }
    
    // 标题输入
    private var titleInputSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("标题")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            TextField("例如：吃药", text: $title)
                .font(AppTheme.Fonts.body)
                .padding(AppTheme.Spacing.medium)
                .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                .cornerRadius(AppTheme.CornerRadius.small)
        }
    }
    
    // 内容输入
    private var contentInputSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("详细内容（可选）")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            TextEditor(text: $content)
                .font(AppTheme.Fonts.body)
                .frame(height: 120)
                .padding(AppTheme.Spacing.small)
                .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                .cornerRadius(AppTheme.CornerRadius.small)
        }
    }
    
    // 时间选择
    private var timeSelectionSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("提醒时间")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            DatePicker("", selection: $selectedTime, displayedComponents: [.hourAndMinute])
                .datePickerStyle(.wheel)
                .labelsHidden()
        }
    }
    
    // 重复类型
    private var recurrenceSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("重复")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            Picker("重复类型", selection: $recurrenceType) {
                Text("一次性").tag(RecurrenceSelection.once)
                Text("每日").tag(RecurrenceSelection.daily)
                Text("每周").tag(RecurrenceSelection.weekly)
            }
            .pickerStyle(.segmented)
            
            if recurrenceType == .weekly {
                Picker("星期", selection: $selectedWeekday) {
                    ForEach(1...7, id: \.self) { day in
                        Text(weekdayName(day)).tag(day)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 120)
            }
        }
    }
    
    // 提醒方式
    private var notificationMethodSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("提醒方式")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            Toggle("推送通知", isOn: $pushEnabled)
                .font(AppTheme.Fonts.body)
            
            Toggle("提示音", isOn: $soundEnabled)
                .font(AppTheme.Fonts.body)
            
            Toggle("震动", isOn: $vibrateEnabled)
                .font(AppTheme.Fonts.body)
        }
    }
    
    // 保存按钮
    private var saveButton: some View {
        Button(action: saveReminder) {
            Text("保存")
        }
        .buttonStyle(LargeButtonStyle(
            backgroundColor: AppTheme.Colors.accentColor,
            foregroundColor: .white,
            fontSize: 32
        ))
        .disabled(selectedMember == nil || title.isEmpty)
        .opacity(selectedMember == nil || title.isEmpty ? 0.5 : 1.0)
    }
    
    private func saveReminder() {
        guard let member = selectedMember else { return }
        
        let recurrence: ReminderTask.RecurrenceType
        switch recurrenceType {
        case .once:
            recurrence = .once
        case .daily:
            recurrence = .daily
        case .weekly:
            recurrence = .weekly(weekday: selectedWeekday)
        }
        
        let task = ReminderTask(
            targetMember: member.id,
            title: title,
            content: content,
            icon: selectedIcon,
            time: selectedTime,
            recurrence: recurrence,
            notificationMethod: ReminderTask.NotificationMethod(
                push: pushEnabled,
                sound: soundEnabled,
                vibrate: vibrateEnabled
            )
        )
        
        viewModel.addReminder(task)
        dismiss()
    }
    
    private func weekdayName(_ day: Int) -> String {
        let names = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        return names[day - 1]
    }
}

// 成员按钮
struct MemberButton: View {
    let member: FamilyMember
    let isSelected: Bool
    let action: () -> Void
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(member.role.icon)
                    .font(.system(size: 48))
                
                Text(member.name)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            }
            .frame(width: 100, height: 100)
            .background(isSelected ? AppTheme.Colors.accentColor.opacity(0.3) : AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
            .cornerRadius(AppTheme.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.medium)
                    .stroke(isSelected ? AppTheme.Colors.accentColor : Color.clear, lineWidth: 3)
            )
        }
    }
}

#Preview {
    AddReminderView()
        .environmentObject(AppViewModel())
}

