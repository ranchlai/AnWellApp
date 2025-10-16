//
//  GroupSettingsView.swift
//  AnWellApp
//
//  群组设置页面
//

import SwiftUI

struct GroupSettingsView: View {
    let group: FamilyGroup
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var groupName: String
    @State private var groupDescription: String
    @State private var selectedIcon: String
    @State private var allowMemberInvite: Bool
    @State private var requireApproval: Bool
    @State private var maxMembers: Int
    @State private var isPrivate: Bool
    @State private var showDeleteConfirmation = false
    
    let availableIcons = [
        "👨‍👩‍👧‍👦", "👴👵", "👨‍👩‍👦", "👨‍👩‍👧", "👨‍👧‍👦", "👩‍👧‍👦",
        "👨‍👦", "👨‍👧", "👩‍👦", "👩‍👧", "👴", "👵",
        "🏠", "❤️", "🌟", "📚", "🎯", "🎉"
    ]
    
    init(group: FamilyGroup) {
        self.group = group
        self._groupName = State(initialValue: group.name)
        self._groupDescription = State(initialValue: group.description ?? "")
        self._selectedIcon = State(initialValue: group.icon)
        self._allowMemberInvite = State(initialValue: group.settings.allowMemberInvite)
        self._requireApproval = State(initialValue: group.settings.requireApproval)
        self._maxMembers = State(initialValue: group.settings.maxMembers)
        self._isPrivate = State(initialValue: group.settings.isPrivate)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.large) {
                        // 基本信息
                        basicInfoSection
                        
                        // 权限设置
                        permissionsSection
                        
                        // 危险操作
                        dangerousActionsSection
                    }
                    .padding(AppTheme.Spacing.medium)
                }
            }
            .navigationTitle("群组设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.body)
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        saveSettings()
                    }
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.accentColor)
                }
            }
        }
        .alert("删除群组", isPresented: $showDeleteConfirmation) {
            Button("取消", role: .cancel) { }
            Button("删除", role: .destructive) {
                deleteGroup()
            }
        } message: {
            Text("确定要删除这个群组吗？此操作不可撤销。")
        }
    }
    
    // 基本信息区域
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
                Text("基本信息")
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            // 群组图标选择
            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                Text("群组图标")
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: AppTheme.Spacing.small) {
                    ForEach(availableIcons, id: \.self) { icon in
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
            
            // 群组名称
            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                Text("群组名称")
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                
                TextField("请输入群组名称", text: $groupName)
                    .font(AppTheme.Fonts.body)
                    .padding(AppTheme.Spacing.medium)
                    .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                    .cornerRadius(AppTheme.CornerRadius.small)
            }
            
            // 群组描述
            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                Text("群组描述")
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                
                TextEditor(text: $groupDescription)
                    .font(AppTheme.Fonts.body)
                    .frame(height: 80)
                    .padding(AppTheme.Spacing.small)
                    .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                    .cornerRadius(AppTheme.CornerRadius.small)
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
    
    // 权限设置区域
    private var permissionsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("权限设置")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            VStack(spacing: AppTheme.Spacing.medium) {
                Toggle("允许成员邀请其他人", isOn: $allowMemberInvite)
                    .font(AppTheme.Fonts.body)
                
                Toggle("需要管理员审批", isOn: $requireApproval)
                    .font(AppTheme.Fonts.body)
                
                Toggle("私人群组", isOn: $isPrivate)
                    .font(AppTheme.Fonts.body)
                
                VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                    Text("最大成员数: \(maxMembers)")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    Slider(value: Binding(
                        get: { Double(maxMembers) },
                        set: { maxMembers = Int($0) }
                    ), in: 5...50, step: 1)
                    .accentColor(AppTheme.Colors.accentColor)
                }
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
    
    // 危险操作区域
    private var dangerousActionsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("危险操作")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(.red)
            
            Button(action: {
                showDeleteConfirmation = true
            }) {
                HStack {
                    Image(systemName: "trash.fill")
                        .font(.system(size: 20))
                    Text("删除群组")
                        .font(AppTheme.Fonts.body)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.medium)
                .background(Color.red)
                .cornerRadius(AppTheme.CornerRadius.small)
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
    
    private func saveSettings() {
        if let index = viewModel.familyGroups.firstIndex(where: { $0.id == group.id }) {
            viewModel.familyGroups[index].name = groupName
            viewModel.familyGroups[index].description = groupDescription.isEmpty ? nil : groupDescription
            viewModel.familyGroups[index].icon = selectedIcon
            viewModel.familyGroups[index].settings.allowMemberInvite = allowMemberInvite
            viewModel.familyGroups[index].settings.requireApproval = requireApproval
            viewModel.familyGroups[index].settings.maxMembers = maxMembers
            viewModel.familyGroups[index].settings.isPrivate = isPrivate
        }
        
        dismiss()
    }
    
    private func deleteGroup() {
        // 从群组列表中移除
        viewModel.familyGroups.removeAll { $0.id == group.id }
        
        // 从所有成员的群组列表中移除
        for memberId in group.members {
            if let memberIndex = viewModel.familyMembers.firstIndex(where: { $0.id == memberId }) {
                viewModel.familyMembers[memberIndex].groups.removeAll { $0 == group.id }
            }
        }
        
        dismiss()
    }
}

#Preview {
    GroupSettingsView(group: FamilyGroup.sampleGroups[0])
        .environmentObject(AppViewModel())
}
