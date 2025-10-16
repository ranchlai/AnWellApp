//
//  ReminderListView.swift
//  AnWellApp
//
//  提醒列表页面
//

import SwiftUI

struct ReminderListView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showAddReminder = false
    
    var body: some View {
        ZStack {
            AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: AppTheme.Spacing.large) {
                    // 今日任务
                    sectionHeader(title: "今日任务", icon: "📅")
                    
                    let todayTasks = viewModel.getTodayTasks()
                    if todayTasks.isEmpty {
                        emptyStateView(message: "今天没有任务")
                    } else {
                        ForEach(todayTasks) { task in
                            ReminderCardView(task: task)
                        }
                    }
                    
                    Divider()
                        .padding(.vertical, AppTheme.Spacing.medium)
                    
                    // 周计划
                    sectionHeader(title: "周计划", icon: "📆")
                    
                    let weeklyTasks = viewModel.getWeeklyTasks()
                    if weeklyTasks.isEmpty {
                        emptyStateView(message: "暂无周计划")
                    } else {
                        ForEach(weeklyTasks) { task in
                            ReminderCardView(task: task)
                        }
                    }
                }
                .padding(AppTheme.Spacing.medium)
            }
        }
        .navigationTitle("我的提醒")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showAddReminder = true
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(AppTheme.Colors.accentColor)
                }
            }
        }
        .sheet(isPresented: $showAddReminder) {
            AddReminderView()
        }
    }
    
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack {
            Text(icon)
                .font(.system(size: 36))
            
            Text(title)
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
        }
    }
    
    private func emptyStateView(message: String) -> some View {
        Text(message)
            .font(AppTheme.Fonts.body)
            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.5))
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, AppTheme.Spacing.large)
    }
}

// 提醒卡片视图
struct ReminderCardView: View {
    let task: ReminderTask
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showDetails = false
    
    var body: some View {
        Button(action: {
            showDetails = true
        }) {
            HStack(spacing: AppTheme.Spacing.medium) {
                // 图标
                Text(task.icon)
                    .font(.system(size: 56))
                
                VStack(alignment: .leading, spacing: 8) {
                    // 时间和对象
                    HStack {
                        Text(taskTimeString)
                            .font(AppTheme.Fonts.headline)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                        
                        if let member = viewModel.getFamilyMember(by: task.targetMember) {
                            Text(member.role.icon)
                                .font(.system(size: 24))
                            
                            Text(member.name)
                                .font(AppTheme.Fonts.body)
                                .foregroundColor(AppTheme.Colors.accentColor)
                        }
                    }
                    
                    // 标题
                    Text(task.title)
                        .font(AppTheme.Fonts.body)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    // 内容
                    if !task.content.isEmpty {
                        Text(task.content)
                            .font(AppTheme.Fonts.caption)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                            .lineLimit(2)
                    }
                    
                    // 重复类型
                    Text(task.recurrence.description)
                        .font(AppTheme.Fonts.caption)
                        .foregroundColor(AppTheme.Colors.accentColor.opacity(0.8))
                }
                
                Spacer()
                
                // 完成状态
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 36))
                    .foregroundColor(task.isCompleted ? AppTheme.Colors.safeGreen : AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.3))
            }
            .padding(AppTheme.Spacing.medium)
            .taskCardStyle(isDark: viewModel.isDarkMode)
        }
        .buttonStyle(PlainButtonStyle())
        .contextMenu {
            Button(action: {
                viewModel.completeTask(task)
            }) {
                Label("标记完成", systemImage: "checkmark.circle")
            }
            
            Button(role: .destructive, action: {
                viewModel.deleteReminder(task)
            }) {
                Label("删除", systemImage: "trash")
            }
        }
    }
    
    private var taskTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: task.time)
    }
}

#Preview {
    NavigationView {
        ReminderListView()
            .environmentObject(AppViewModel())
    }
}

