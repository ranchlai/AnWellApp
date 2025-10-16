//
//  HomeView.swift
//  AnWellApp
//
//  首页 / 待机界面
//

import SwiftUI
import Combine

struct HomeView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var currentTime = Date()
    @State private var showQuickReminder = false
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景色
                AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                    .ignoresSafeArea()
                
                VStack(spacing: AppTheme.Spacing.large) {
                    // 时间和日期
                    timeSection
                    
                    // 今日任务列表
                    todayTasksSection
                    
                    Spacer()
                    
                    // 底部导航按钮
                    navigationButtons
                }
                .padding(AppTheme.Spacing.medium)
            }
        }
        .onReceive(timer) { _ in
            currentTime = Date()
        }
        .sheet(isPresented: $showQuickReminder) {
            QuickReminderView()
        }
    }
    
    // 时间和日期区域
    private var timeSection: some View {
        VStack(spacing: AppTheme.Spacing.small) {
            Text(timeFormatter.string(from: currentTime))
                .font(AppTheme.Fonts.largeTitle)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
            
            Text(dateFormatter.string(from: currentTime))
                .font(AppTheme.Fonts.headline)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
        }
        .padding(.top, AppTheme.Spacing.large)
    }
    
    // 今日任务区域
    private var todayTasksSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.medium) {
            Text("今日任务")
                .font(AppTheme.Fonts.title2)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                .padding(.leading, AppTheme.Spacing.small)
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.small) {
                    let todayTasks = viewModel.getTodayTasks().prefix(5)
                    
                    if todayTasks.isEmpty {
                        Text("今天没有待办任务")
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.5))
                            .padding(.vertical, AppTheme.Spacing.large)
                    } else {
                        ForEach(Array(todayTasks)) { task in
                            TaskRowView(task: task)
                        }
                    }
                }
            }
        }
    }
    
    // 底部导航按钮
    private var navigationButtons: some View {
        VStack(spacing: AppTheme.Spacing.medium) {
            // 快速提醒按钮
            Button(action: {
                showQuickReminder = true
            }) {
                HStack {
                    Text("⚡")
                        .font(.system(size: 32))
                    Text("快速提醒")
                        .font(AppTheme.Fonts.title2)
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.medium)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [AppTheme.Colors.accentColor, AppTheme.Colors.accentColor.opacity(0.8)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(AppTheme.CornerRadius.medium)
            }
            
            HStack(spacing: AppTheme.Spacing.small) {
                NavigationLink(destination: ReminderListView()) {
                    NavigationButtonView(icon: "📋", title: "我的提醒")
                }
                
                NavigationLink(destination: FamilyLocationView()) {
                    NavigationButtonView(icon: "📍", title: "家人位置")
                }
            }
            
            HStack(spacing: AppTheme.Spacing.small) {
                NavigationLink(destination: FamilyMembersView()) {
                    NavigationButtonView(icon: "👨‍👩‍👧‍👦", title: "家人")
                }
                
                NavigationLink(destination: FamilyGroupsView()) {
                    NavigationButtonView(icon: "👥", title: "群组")
                }
            }
            
            HStack(spacing: AppTheme.Spacing.small) {
                NavigationLink(destination: SettingsView()) {
                    NavigationButtonView(icon: "⚙️", title: "设置")
                }
                
                NavigationLink(destination: EmptyView()) {
                    NavigationButtonView(icon: "📊", title: "统计")
                }
            }
        }
        .padding(.bottom, AppTheme.Spacing.medium)
    }
    
    // 时间格式化
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }
    
    // 日期格式化
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年MM月dd日 EEEE"
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter
    }
}

// 任务行视图
struct TaskRowView: View {
    let task: ReminderTask
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.small) {
            Text(task.icon)
                .font(.system(size: 40))
            
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(taskTimeString)
                        .font(AppTheme.Fonts.headline)
                        .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                    
                    if let member = viewModel.getFamilyMember(by: task.targetMember) {
                        Text(member.name)
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.accentColor)
                    }
                }
                
                Text(task.title)
                    .font(AppTheme.Fonts.body)
                    .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.8))
            }
            
            Spacer()
            
            Button(action: {
                viewModel.completeTask(task)
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 32))
                    .foregroundColor(task.isCompleted ? AppTheme.Colors.safeGreen : AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.3))
            }
        }
        .padding(AppTheme.Spacing.medium)
        .taskCardStyle(isDark: viewModel.isDarkMode)
    }
    
    private var taskTimeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: task.time)
    }
}

// 导航按钮视图
struct NavigationButtonView: View {
    let icon: String
    let title: String
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.tiny) {
            Text(icon)
                .font(.system(size: 48))
            
            Text(title)
                .font(AppTheme.Fonts.body)
                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.large)
        .background(AppTheme.Colors.cardBackground(isDark: viewModel.isDarkMode))
        .cornerRadius(AppTheme.CornerRadius.medium)
    }
}

#Preview {
    HomeView()
        .environmentObject(AppViewModel())
}

