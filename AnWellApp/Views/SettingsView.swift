//
//  SettingsView.swift
//  AnWellApp
//
//  设置页面
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var viewModel: AppViewModel
    @State private var showFallDetectionTest = false
    
    var body: some View {
        ZStack {
            AppTheme.Colors.background(isDark: viewModel.isDarkMode)
                .ignoresSafeArea()
            
            List {
                // 显示设置
                Section {
                    Toggle(isOn: $viewModel.isDarkMode) {
                        HStack {
                            Image(systemName: viewModel.isDarkMode ? "moon.fill" : "sun.max.fill")
                                .font(.system(size: 28))
                                .foregroundColor(AppTheme.Colors.accentColor)
                            
                            Text(viewModel.isDarkMode ? "深色模式" : "浅色模式")
                                .font(AppTheme.Fonts.body)
                        }
                    }
                    .toggleStyle(SwitchToggleStyle(tint: AppTheme.Colors.accentColor))
                } header: {
                    Text("显示")
                        .font(AppTheme.Fonts.headline)
                }
                
                // 紧急功能
                Section {
                    Button(action: {
                        showFallDetectionTest = true
                    }) {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.red)
                            
                            Text("测试跌倒检测")
                                .font(AppTheme.Fonts.body)
                                .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode))
                        }
                    }
                } header: {
                    Text("紧急功能")
                        .font(AppTheme.Fonts.headline)
                }
                
                // 关于
                Section {
                    HStack {
                        Text("应用名称")
                            .font(AppTheme.Fonts.body)
                        Spacer()
                        Text("安好 (Anwell)")
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    }
                    
                    HStack {
                        Text("版本")
                            .font(AppTheme.Fonts.body)
                        Spacer()
                        Text("1.0.0 (MVP)")
                            .font(AppTheme.Fonts.body)
                            .foregroundColor(AppTheme.Colors.text(isDark: viewModel.isDarkMode).opacity(0.7))
                    }
                } header: {
                    Text("关于")
                        .font(AppTheme.Fonts.headline)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("设置")
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(isPresented: $showFallDetectionTest) {
            EmergencyAlertView()
        }
    }
}

#Preview {
    NavigationView {
        SettingsView()
            .environmentObject(AppViewModel())
    }
}

