//
//  ReminderTask.swift
//  AnWellApp
//
//  提醒任务数据模型
//

import Foundation

struct ReminderTask: Identifiable, Codable {
    var id: UUID = UUID()
    var targetMember: UUID // 提醒对象（家庭成员ID）
    var title: String
    var content: String
    var icon: String
    var time: Date
    var recurrence: RecurrenceType
    var location: TaskLocation?
    var notificationMethod: NotificationMethod
    var isCompleted: Bool = false
    var createdBy: UUID? // 创建者ID
    var createdAt: Date = Date()
    
    enum RecurrenceType: Codable {
        case once // 一次性
        case daily // 每日
        case weekly(weekday: Int) // 每周特定日期 (1-7, 1=周一)
        case custom(days: [Int]) // 自定义多日
        
        var description: String {
            switch self {
            case .once:
                return "一次性"
            case .daily:
                return "每日"
            case .weekly(let day):
                return "每周\(weekdayName(day))"
            case .custom:
                return "自定义"
            }
        }
        
        private func weekdayName(_ day: Int) -> String {
            let names = ["一", "二", "三", "四", "五", "六", "日"]
            return names[day - 1]
        }
    }
    
    struct TaskLocation: Codable {
        var latitude: Double
        var longitude: Double
        var address: String
    }
    
    struct NotificationMethod: Codable {
        var push: Bool = true
        var sound: Bool = true
        var vibrate: Bool = true
    }
    
    // 判断是否是今日任务
    func isTodayTask() -> Bool {
        let calendar = Calendar.current
        switch recurrence {
        case .once:
            return calendar.isDateInToday(time)
        case .daily:
            return true
        case .weekly(let weekday):
            let today = calendar.component(.weekday, from: Date())
            // Calendar.weekday: 1=周日, 2=周一... 我们的weekday: 1=周一
            let adjustedToday = today == 1 ? 7 : today - 1
            return adjustedToday == weekday
        case .custom(let days):
            let today = calendar.component(.weekday, from: Date())
            let adjustedToday = today == 1 ? 7 : today - 1
            return days.contains(adjustedToday)
        }
    }
}

// 示例数据
extension ReminderTask {
    static let sampleTasks: [ReminderTask] = [
        ReminderTask(
            targetMember: FamilyMember.sampleMembers[0].id,
            title: "吃药",
            content: "记得按时服用降压药",
            icon: "💊",
            time: Calendar.current.date(bySettingHour: 19, minute: 0, second: 0, of: Date()) ?? Date(),
            recurrence: .daily,
            notificationMethod: ReminderTask.NotificationMethod()
        ),
        ReminderTask(
            targetMember: FamilyMember.sampleMembers[1].id,
            title: "写作业",
            content: "完成今天的数学作业",
            icon: "✏️",
            time: Calendar.current.date(bySettingHour: 20, minute: 0, second: 0, of: Date()) ?? Date(),
            recurrence: .custom(days: [1, 2, 3, 4, 5]), // 周一到周五
            notificationMethod: ReminderTask.NotificationMethod()
        ),
        ReminderTask(
            targetMember: FamilyMember.sampleMembers[1].id,
            title: "钢琴课",
            content: "下午钢琴班上课",
            icon: "🎹",
            time: Calendar.current.date(bySettingHour: 16, minute: 0, second: 0, of: Date()) ?? Date(),
            recurrence: .weekly(weekday: 3), // 周三
            notificationMethod: ReminderTask.NotificationMethod()
        ),
        ReminderTask(
            targetMember: FamilyMember.sampleMembers[0].id,
            title: "散步",
            content: "晚饭后到公园散步",
            icon: "🚶",
            time: Calendar.current.date(bySettingHour: 18, minute: 30, second: 0, of: Date()) ?? Date(),
            recurrence: .daily,
            notificationMethod: ReminderTask.NotificationMethod()
        )
    ]
}

