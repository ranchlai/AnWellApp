//
//  NotificationManager.swift
//  AnWellApp
//
//  本地通知管理服务
//

import Foundation
import UserNotifications

class NotificationManager {
    static let shared = NotificationManager()
    
    private init() {}
    
    // 请求通知权限
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("通知权限请求失败: \(error.localizedDescription)")
                    completion(false)
                } else {
                    completion(granted)
                }
            }
        }
    }
    
    // 调度提醒通知
    func scheduleReminder(for task: ReminderTask) {
        let content = UNMutableNotificationContent()
        content.title = "\(task.icon) \(task.title)"
        content.body = task.content
        content.sound = task.notificationMethod.sound ? .default : nil
        content.userInfo = ["taskId": task.id.uuidString]
        
        // 根据重复类型创建触发器
        let trigger: UNNotificationTrigger
        
        let calendar = Calendar.current
        var dateComponents = calendar.dateComponents([.hour, .minute], from: task.time)
        
        switch task.recurrence {
        case .once:
            // 一次性提醒
            let triggerDate = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: task.time)
            trigger = UNCalendarNotificationTrigger(dateMatching: triggerDate, repeats: false)
            
        case .daily:
            // 每日重复
            trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
        case .weekly(let weekday):
            // 每周特定日期
            dateComponents.weekday = weekday == 7 ? 1 : weekday + 1 // Calendar.weekday: 1=周日
            trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
            
        case .custom(let days):
            // 自定义多日（为每一天创建单独的通知）
            for day in days {
                var dayComponents = dateComponents
                dayComponents.weekday = day == 7 ? 1 : day + 1
                let dayTrigger = UNCalendarNotificationTrigger(dateMatching: dayComponents, repeats: true)
                
                let request = UNNotificationRequest(
                    identifier: "\(task.id.uuidString)-\(day)",
                    content: content,
                    trigger: dayTrigger
                )
                
                UNUserNotificationCenter.current().add(request) { error in
                    if let error = error {
                        print("调度通知失败: \(error.localizedDescription)")
                    }
                }
            }
            return
        }
        
        // 创建通知请求
        let request = UNNotificationRequest(
            identifier: task.id.uuidString,
            content: content,
            trigger: trigger
        )
        
        // 添加通知
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("调度通知失败: \(error.localizedDescription)")
            } else {
                print("成功调度通知: \(task.title)")
            }
        }
    }
    
    // 取消通知
    func cancelReminder(for taskId: UUID) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [taskId.uuidString])
        
        // 取消可能的自定义多日通知
        for day in 1...7 {
            UNUserNotificationCenter.current().removePendingNotificationRequests(
                withIdentifiers: ["\(taskId.uuidString)-\(day)"]
            )
        }
    }
    
    // 取消所有通知
    func cancelAllReminders() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // 获取待处理的通知
    func getPendingNotifications(completion: @escaping ([UNNotificationRequest]) -> Void) {
        UNUserNotificationCenter.current().getPendingNotificationRequests { requests in
            DispatchQueue.main.async {
                completion(requests)
            }
        }
    }
}

