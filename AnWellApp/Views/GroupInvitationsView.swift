//
//  GroupInvitationsView.swift
//  AnWellApp
//
//  群组邀请管理页面
//

import SwiftUI

struct GroupInvitationsView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.medium) {
                        let pendingInvitations = viewModel.getPendingInvitations()
                        
                        if pendingInvitations.isEmpty {
                            emptyStateView
                        } else {
                            ForEach(pendingInvitations) { invitation in
                                GroupInvitationDetailCard(invitation: invitation)
                            }
                        }
                    }
                    .padding(AppTheme.Spacing.medium)
                }
            }
            .navigationTitle("群组邀请")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("完成") {
                        dismiss()
                    }
                    .font(AppTheme.Fonts.body)
                }
            }
        }
    }
    
    // 空状态视图
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.large) {
            Text("📭")
                .font(.system(size: 64))
            
            Text("暂无群组邀请")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            Text("当有人邀请您加入群组时，邀请会显示在这里")
                .font(AppTheme.Fonts.body)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.extraLarge)
    }
}

// 群组邀请详情卡片
struct GroupInvitationDetailCard: View {
    let invitation: GroupInvitation
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.medium) {
            // 邀请信息头部
            HStack(spacing: AppTheme.Spacing.medium) {
                if let group = viewModel.familyGroups.first(where: { $0.id == invitation.groupId }) {
                    Text(group.icon)
                        .font(.system(size: 48))
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(group.name)
                            .font(AppTheme.Fonts.title2)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                        
                        if let description = group.description {
                            Text(description)
                                .font(AppTheme.Fonts.body)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                        }
                    }
                }
                
                Spacer()
            }
            
            // 邀请者信息
            if let inviter = viewModel.familyMembers.first(where: { $0.id == invitation.inviterId }) {
                HStack {
                    Text(inviter.role.icon)
                        .font(.system(size: 24))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("邀请人: \(inviter.name)")
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                        
                        Text("邀请时间: \(DateFormatter.invitationDate.string(from: invitation.createdAt))")
                            .font(AppTheme.Fonts.caption)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    }
                    
                    Spacer()
                }
            }
            
            // 群组信息
            if let group = viewModel.familyGroups.first(where: { $0.id == invitation.groupId }) {
                HStack {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 16))
                        .foregroundColor(AppTheme.Colors.accentColor)
                    
                    Text("\(group.members.count) 名成员")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    Spacer()
                    
                    if group.settings.isPrivate {
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 12))
                            Text("私人群组")
                                .font(AppTheme.Fonts.caption)
                        }
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    }
                }
            }
            
            // 操作按钮
            HStack(spacing: AppTheme.Spacing.medium) {
                Button(action: {
                    viewModel.respondToGroupInvitation(invitation.id, accepted: false)
                }) {
                    Text("拒绝")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.medium)
                        .background(Color.red)
                        .cornerRadius(AppTheme.CornerRadius.small)
                }
                
                Button(action: {
                    viewModel.respondToGroupInvitation(invitation.id, accepted: true)
                }) {
                    Text("接受")
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AppTheme.Spacing.medium)
                        .background(AppTheme.Colors.safeGreen)
                        .cornerRadius(AppTheme.CornerRadius.small)
                }
            }
        }
        .padding(AppTheme.Spacing.medium)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
}

// 扩展DateFormatter
extension DateFormatter {
    static let invitationDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日 HH:mm"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }()
}

#Preview {
    GroupInvitationsView()
        .environmentObject(AppViewModel())
}
