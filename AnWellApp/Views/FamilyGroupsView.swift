//
//  FamilyGroupsView.swift
//  AnWellApp
//
//  家庭群组管理页面
//

import SwiftUI

struct FamilyGroupsView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showCreateGroup = false
    @State private var showInvitations = false
    
    var body: some View {
        ZStack {
            AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.large) {
                    // 邀请通知
                    if !viewModel.getPendingInvitations().isEmpty {
                        invitationsSection
                    }
                    
                    // 我的群组
                    myGroupsSection
                    
                    // 群组功能
                    groupFeaturesSection
                }
                .padding(AppTheme.Spacing.medium)
            }
        }
        .navigationTitle("家庭群组")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    if !viewModel.getPendingInvitations().isEmpty {
                        Button(action: {
                            showInvitations = true
                        }) {
                            ZStack {
                                Image(systemName: "bell.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(AppTheme.Colors.accentColor)
                                
                                Text("\(viewModel.getPendingInvitations().count)")
                                    .font(.caption2)
                                    .foregroundColor(.white)
                                    .frame(width: 16, height: 16)
                                    .background(Color.red)
                                    .clipShape(Circle())
                                    .offset(x: 8, y: -8)
                            }
                        }
                    }
                    
                    Button(action: {
                        showCreateGroup = true
                    }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(AppTheme.Colors.accentColor)
                    }
                }
            }
        }
        .sheet(isPresented: $showCreateGroup) {
            CreateGroupView()
        }
        .sheet(isPresented: $showInvitations) {
            GroupInvitationsView()
        }
    }
    
    // 邀请通知区域
    private var invitationsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.small) {
            HStack {
                Text("📬")
                    .font(.system(size: 24))
                Text("群组邀请")
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                
                Spacer()
                
                Button("查看全部") {
                    showInvitations = true
                }
                .font(AppTheme.Fonts.body)
                .foregroundColor(AppTheme.Colors.accentColor)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.small) {
                    ForEach(viewModel.getPendingInvitations().prefix(3)) { invitation in
                        GroupInvitationCard(invitation: invitation)
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.accentColor.opacity(0.1))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
    
    // 我的群组区域
    private var myGroupsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("我的群组")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            if viewModel.familyGroups.isEmpty {
                VStack(spacing: AppTheme.Spacing.medium) {
                    Text("📭")
                        .font(.system(size: 64))
                    
                    Text("还没有加入任何群组")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    
                    Button("创建群组") {
                        showCreateGroup = true
                    }
                    .buttonStyle(LargeButtonStyle(
                        backgroundColor: AppTheme.Colors.accentColor,
                        foregroundColor: .white,
                        fontSize: 24
                    ))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.large)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 150))], spacing: AppTheme.Spacing.medium) {
                    ForEach(viewModel.familyGroups) { group in
                        NavigationLink(destination: GroupDetailView(group: group)) {
                            GroupCard(group: group)
                        }
                    }
                }
            }
        }
    }
    
    // 群组功能区域
    private var groupFeaturesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("群组功能")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            VStack(spacing: AppTheme.Spacing.small) {
                GroupFeatureButton(
                    icon: "📢",
                    title: "群组提醒",
                    subtitle: "向群组成员发送提醒",
                    action: {
                        // TODO: 实现群组提醒功能
                    }
                )
                
                GroupFeatureButton(
                    icon: "📍",
                    title: "位置共享",
                    subtitle: "查看群组成员位置",
                    action: {
                        // TODO: 实现位置共享功能
                    }
                )
                
                GroupFeatureButton(
                    icon: "📊",
                    title: "群组统计",
                    subtitle: "查看群组活动统计",
                    action: {
                        // TODO: 实现群组统计功能
                    }
                )
            }
        }
    }
}

// 群组卡片
struct GroupCard: View {
    let group: FamilyGroup
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.small) {
            Text(group.icon)
                .font(.system(size: 48))
            
            Text(group.name)
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                .multilineTextAlignment(.center)
            
            if let description = group.description {
                Text(description)
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            
            HStack {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 16))
                Text("\(group.members.count)")
                    .font(AppTheme.Fonts.caption)
            }
            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
        }
        .frame(height: 140)
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
}

// 群组邀请卡片
struct GroupInvitationCard: View {
    let invitation: GroupInvitation
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.small) {
            Text("📬")
                .font(.system(size: 32))
            
            if let group = viewModel.familyGroups.first(where: { $0.id == invitation.groupId }),
               let inviter = viewModel.familyMembers.first(where: { $0.id == invitation.inviterId }) {
                Text(group.name)
                    .font(AppTheme.Fonts.headline)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    .multilineTextAlignment(.center)
                
                Text("\(inviter.name) 邀请您加入")
                    .font(AppTheme.Fonts.caption)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            
            HStack(spacing: AppTheme.Spacing.tiny) {
                Button("接受") {
                    viewModel.respondToGroupInvitation(invitation.id, accepted: true)
                }
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(AppTheme.Colors.safeGreen)
                .cornerRadius(12)
                
                Button("拒绝") {
                    viewModel.respondToGroupInvitation(invitation.id, accepted: false)
                }
                .font(AppTheme.Fonts.caption)
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.red)
                .cornerRadius(12)
            }
        }
        .frame(width: 140, height: 120)
        .padding(AppTheme.Spacing.small)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.small)
    }
}

// 群组功能按钮
struct GroupFeatureButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.medium) {
                Text(icon)
                    .font(.system(size: 32))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(AppTheme.Fonts.headline)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    Text(subtitle)
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16))
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.5))
            }
            .padding(AppTheme.Spacing.medium)
            .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
            .cornerRadius(AppTheme.CornerRadius.medium)
        }
    }
}

#Preview {
    NavigationView {
        FamilyGroupsView()
            .environmentObject(AppViewModel())
    }
}
