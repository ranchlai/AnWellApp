//
//  ContentView.swift
//  AnWellApp
//
//  Created by 赖勇铨 on 2025/10/15.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: AppViewModel
    
    var body: some View {
        ZStack {
            // 主界面
            HomeView()
            
            // 紧急警报覆盖层
            if viewModel.showEmergencyAlert {
                EmergencyAlertView()
            }
            
            // 提醒触发覆盖层
            if let reminder = viewModel.activeReminder {
                ReminderAlertView(task: reminder)
            }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(AppViewModel())
}
