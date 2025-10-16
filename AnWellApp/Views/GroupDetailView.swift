//
//  GroupDetailView.swift
//  AnWellApp
//
//  群组详情页面
//

import SwiftUI

struct GroupDetailView: View {
    let group: FamilyGroup
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showInviteMembers = false
    @State private var showGroupSettings = false
    
    var body: some View {
        ZStack {
            AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.large) {
                    // 群组信息头部
                    groupHeaderSection
                    
                    // 成员列表
                    membersSection
                    
                    // 群组功能
                    groupActionsSection
                    
                    // 群组统计
                    groupStatsSection
                }
                .padding(AppTheme.Spacing.medium)
            }
        }
        .navigationTitle(group.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack {
                    Button(action: {
                        showInviteMembers = true
                    }) {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 24))
                            .foregroundColor(AppTheme.Colors.accentColor)
                    }
                    
                    Button(action: {
                        showGroupSettings = true
                    }) {
                        Image(systemName: "gear")
                            .font(.system(size: 24))
                            .foregroundColor(AppTheme.Colors.accentColor)
                    }
                }
            }
        }
        .sheet(isPresented: $showInviteMembers) {
            InviteMembersView(group: group)
        }
        .sheet(isPresented: $showGroupSettings) {
            GroupSettingsView(group: group)
        }
    }
    
    // 群组信息头部
    private var groupHeaderSection: some View {
        VStack(spacing: AppTheme.Spacing.medium) {
            Text(group.icon)
                .font(.system(size: 80))
            
            Text(group.name)
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                .multilineTextAlignment(.center)
            
            if let description = group.description {
                Text(description)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, AppTheme.Spacing.large)
            }
            
            HStack(spacing: AppTheme.Spacing.large) {
                GroupStatItem(
                    icon: "person.2.fill",
                    title: "成员",
                    value: "\(group.members.count)"
                )
                
                GroupStatItem(
                    icon: "clock.fill",
                    title: "创建时间",
                    value: DateFormatter.shortDate.string(from: group.createdAt)
                )
            }
            .padding(.top, AppTheme.Spacing.medium)
        }
        .padding(AppTheme.Spacing.large)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.large)
    }
    
    // 成员列表区域
    private var membersSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            HStack {
                Text("群组成员")
                    .font(AppTheme.Fonts.title2)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                
                Spacer()
                
                Text("\(group.members.count) 人")
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
            }
            
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: AppTheme.Spacing.medium) {
                ForEach(viewModel.getGroupMembers(for: group.id)) { member in
                    GroupMemberCard(member: member)
                }
            }
        }
    }
    
    // 群组功能区域
    private var groupActionsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("群组功能")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            VStack(spacing: AppTheme.Spacing.small) {
                GroupActionButton(
                    icon: "bell.fill",
                    title: "发送群组提醒",
                    subtitle: "向所有成员发送提醒",
                    action: {
                        // TODO: 实现群组提醒功能
                    }
                )
                
                GroupActionButton(
                    icon: "location.fill",
                    title: "查看成员位置",
                    subtitle: "实时查看成员位置信息",
                    action: {
                        // TODO: 实现位置查看功能
                    }
                )
                
                GroupActionButton(
                    icon: "chart.bar.fill",
                    title: "群组统计",
                    subtitle: "查看群组活动数据",
                    action: {
                        // TODO: 实现统计功能
                    }
                )
            }
        }
    }
    
    // 群组统计区域
    private var groupStatsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("群组统计")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            HStack(spacing: AppTheme.Spacing.medium) {
                GroupStatCard(
                    icon: "bell.fill",
                    title: "今日提醒",
                    value: "3",
                    color: AppTheme.Colors.accentColor
                )
                
                GroupStatCard(
                    icon: "checkmark.circle.fill",
                    title: "已完成",
                    value: "8",
                    color: AppTheme.Colors.safeGreen
                )
                
                GroupStatCard(
                    icon: "clock.fill",
                    title: "待处理",
                    value: "2",
                    color: Color.orange
                )
            }
        }
    }
}

// 群组成员卡片
struct GroupMemberCard: View {
    let member: FamilyMember
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.small) {
            ZStack {
                Text(member.role.icon)
                    .font(.system(size: 40))
                
                // 在线状态指示器
                if member.isOnline {
                    Circle()
                        .fill(AppTheme.Colors.safeGreen)
                        .frame(width: 12, height: 12)
                        .offset(x: 15, y: -15)
                }
            }
            
            Text(member.name)
                .font(AppTheme.Fonts.body)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                .multilineTextAlignment(.center)
            
            Text(member.role.rawValue)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(AppTheme.Colors.accentColor)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.small)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.small)
    }
}

// 群组统计项
struct GroupStatItem: View {
    let icon: String
    let title: String
    let value: String
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(AppTheme.Colors.accentColor)
            
            Text(value)
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            Text(title)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }
}

// 群组功能按钮
struct GroupActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AppTheme.Spacing.medium) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(AppTheme.Colors.accentColor)
                    .frame(width: 32)
                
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

// 群组统计卡片
struct GroupStatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.small) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            Text(title)
                .font(AppTheme.Fonts.caption)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
}

// 扩展DateFormatter
extension DateFormatter {
    static let shortDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }()
}

#Preview {
    NavigationView {
        GroupDetailView(group: FamilyGroup.sampleGroups[0])
            .environmentObject(AppViewModel())
    }
}
