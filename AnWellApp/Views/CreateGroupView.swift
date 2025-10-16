//
//  CreateGroupView.swift
//  AnWellApp
//
//  创建家庭群组页面
//

import SwiftUI

struct CreateGroupView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var groupName = ""
    @State private var groupDescription = ""
    @State private var selectedIcon = "👨‍👩‍👧‍👦"
    @State private var allowMemberInvite = true
    @State private var requireApproval = false
    @State private var maxMembers = 20
    @State private var isPrivate = false
    
    let availableIcons = [
        "👨‍👩‍👧‍👦", "👴👵", "👨‍👩‍👦", "👨‍👩‍👧", "👨‍👧‍👦", "👩‍👧‍👦",
        "👨‍👦", "👨‍👧", "👩‍👦", "👩‍👧", "👴", "👵",
        "🏠", "❤️", "🌟", "📚", "🎯", "🎉"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.large) {
                        // 群组图标选择
                        iconSelectionSection
                        
                        // 基本信息
                        basicInfoSection
                        
                        // 群组设置
                        groupSettingsSection
                        
                        // 创建按钮
                        createButton
                    }
                    .padding(AppTheme.Spacing.medium)
                }
            }
            .navigationTitle("创建群组")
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
    
    // 图标选择区域
    private var iconSelectionSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("选择群组图标")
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
    }
    
    // 基本信息区域
    private var basicInfoSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
                Text("基本信息")
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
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
            
            VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
                Text("群组描述（可选）")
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
    }
    
    // 群组设置区域
    private var groupSettingsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("群组设置")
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
            .padding(AppTheme.Spacing.medium)
            .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
            .cornerRadius(AppTheme.CornerRadius.medium)
        }
    }
    
    // 创建按钮
    private var createButton: some View {
        Button(action: createGroup) {
            Text("创建群组")
        }
        .buttonStyle(LargeButtonStyle(
            backgroundColor: AppTheme.Colors.accentColor,
            foregroundColor: .white,
            fontSize: 32
        ))
        .disabled(groupName.isEmpty)
        .opacity(groupName.isEmpty ? 0.5 : 1.0)
    }
    
    private func createGroup() {
        guard let currentUser = viewModel.currentUser else { return }
        
        let group = FamilyGroup(
            name: groupName,
            description: groupDescription.isEmpty ? nil : groupDescription,
            icon: selectedIcon,
            members: [currentUser.id],
            createdBy: currentUser.id,
            settings: FamilyGroup.GroupSettings(
                allowMemberInvite: allowMemberInvite,
                requireApproval: requireApproval,
                maxMembers: maxMembers,
                isPrivate: isPrivate
            )
        )
        
        // 添加到ViewModel
        viewModel.familyGroups.append(group)
        
        // 更新当前用户的群组列表
        if let index = viewModel.familyMembers.firstIndex(where: { $0.id == currentUser.id }) {
            viewModel.familyMembers[index].groups.append(group.id)
        }
        
        dismiss()
    }
}

#Preview {
    CreateGroupView()
        .environmentObject(AppViewModel())
}
