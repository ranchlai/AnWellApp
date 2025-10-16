//
//  InviteMembersView.swift
//  AnWellApp
//
//  邀请成员加入群组页面
//

import SwiftUI

struct InviteMembersView: View {
    let group: FamilyGroup
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var selectedMembers: Set<UUID> = []
    @State private var searchText = ""
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                VStack(spacing: AppTheme.Spacing.medium) {
                    // 搜索栏
                    searchSection
                    
                    // 成员列表
                    membersListSection
                    
                    // 底部操作栏
                    bottomActionBar
                }
                .padding(AppTheme.Spacing.medium)
            }
            .navigationTitle("邀请成员")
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
    
    // 搜索区域
    private var searchSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            Text("选择要邀请的家庭成员")
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.5))
                
                TextField("搜索成员", text: $searchText)
                    .font(AppTheme.Fonts.body)
            }
            .padding(AppTheme.Spacing.medium)
            .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
            .cornerRadius(AppTheme.CornerRadius.small)
        }
    }
    
    // 成员列表区域
    private var membersListSection: some View {
        ScrollView {
            LazyVStack(spacing: AppTheme.Spacing.small) {
                ForEach(availableMembers) { member in
                    InviteMemberRow(
                        member: member,
                        isSelected: selectedMembers.contains(member.id),
                        isAlreadyInGroup: group.members.contains(member.id),
                        onToggle: {
                            if selectedMembers.contains(member.id) {
                                selectedMembers.remove(member.id)
                            } else {
                                selectedMembers.insert(member.id)
                            }
                        }
                    )
                }
            }
        }
    }
    
    // 底部操作栏
    private var bottomActionBar: some View {
        VStack(spacing: AppTheme.Spacing.small) {
            if !selectedMembers.isEmpty {
                Text("已选择 \(selectedMembers.count) 名成员")
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
            }
            
            Button(action: sendInvitations) {
                Text("发送邀请")
            }
            .buttonStyle(LargeButtonStyle(
                backgroundColor: AppTheme.Colors.accentColor,
                foregroundColor: .white,
                fontSize: 32
            ))
            .disabled(selectedMembers.isEmpty)
            .opacity(selectedMembers.isEmpty ? 0.5 : 1.0)
        }
        .padding(.top, AppTheme.Spacing.medium)
    }
    
    // 可邀请的成员（排除已在群组中的成员）
    private var availableMembers: [FamilyMember] {
        let filtered = viewModel.familyMembers.filter { !group.members.contains($0.id) }
        
        if searchText.isEmpty {
            return filtered
        } else {
            return filtered.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    private func sendInvitations() {
        guard let currentUser = viewModel.currentUser else { return }
        
        for memberId in selectedMembers {
            viewModel.inviteMemberToGroup(
                groupId: group.id,
                inviteeId: memberId,
                inviterId: currentUser.id
            )
        }
        
        dismiss()
    }
}

// 邀请成员行
struct InviteMemberRow: View {
    let member: FamilyMember
    let isSelected: Bool
    let isAlreadyInGroup: Bool
    let onToggle: () -> Void
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.medium) {
            // 头像
            ZStack {
                Text(member.role.icon)
                    .font(.system(size: 40))
                
                if member.isOnline {
                    Circle()
                        .fill(AppTheme.Colors.safeGreen)
                        .frame(width: 12, height: 12)
                        .offset(x: 15, y: -15)
                }
            }
            
            // 成员信息
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(member.name)
                        .font(AppTheme.Fonts.headline)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    if member.isEmergencyContact {
                        Image(systemName: "star.fill")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow)
                    }
                }
                
                Text(member.role.rawValue)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.accentColor)
                
                if let phone = member.phoneNumber {
                    Text(phone)
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                }
            }
            
            Spacer()
            
            // 选择状态
            if isAlreadyInGroup {
                Text("已在群组")
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
                    .cornerRadius(12)
            } else {
                Button(action: onToggle) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 24))
                        .foregroundColor(isSelected ? AppTheme.Colors.accentColor : AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.3))
                }
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.small)
        .opacity(isAlreadyInGroup ? 0.5 : 1.0)
    }
}

#Preview {
    InviteMembersView(group: FamilyGroup.sampleGroups[0])
        .environmentObject(AppViewModel())
}
