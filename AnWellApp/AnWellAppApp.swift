//
//  AnWellAppApp.swift
//  AnWellApp
//
//  Created by 赖勇铨 on 2025/10/15.
//

import SwiftUI
import UserNotifications

@main
struct AnWellAppApp: App {
    @StateObject private var viewModel = AppViewModel()
    
    init() {
        // 请求通知权限
        NotificationManager.shared.requestAuthorization { granted in
            print("通知权限: \(granted ? "已授予" : "未授予")")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
