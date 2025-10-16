# 安好 (Anwell) - 开发文档

## 🏗️ 项目架构

### MVVM 架构

```
┌─────────────┐
│   Views     │  ← SwiftUI 视图
└──────┬──────┘
       │ 绑定
       ↓
┌─────────────┐
│ ViewModel   │  ← 业务逻辑和状态管理
└──────┬──────┘
       │ 操作
       ↓
┌─────────────┐
│   Models    │  ← 数据模型
└─────────────┘
       │
       ↓
┌─────────────┐
│  Services   │  ← 通知、位置等服务
└─────────────┘
```

## 📁 目录结构

```
AnWellApp/
├── Models/                      # 数据模型层
│   ├── FamilyMember.swift      # 家庭成员模型
│   └── ReminderTask.swift      # 提醒任务模型
│
├── ViewModels/                  # 视图模型层
│   └── AppViewModel.swift      # 主视图模型（状态管理）
│
├── Views/                       # 视图层
│   ├── HomeView.swift          # 首页
│   ├── ReminderListView.swift  # 提醒列表
│   ├── AddReminderView.swift   # 添加提醒
│   ├── ReminderAlertView.swift # 提醒触发界面
│   ├── EmergencyAlertView.swift # 紧急警报
│   ├── FamilyLocationView.swift # 家人位置
│   ├── FamilyMembersView.swift # 家庭成员管理
│   └── SettingsView.swift      # 设置
│
├── Services/                    # 服务层
│   └── NotificationManager.swift # 通知管理服务
│
├── Theme/                       # 主题配置
│   └── AppTheme.swift          # 颜色、字体、间距配置
│
├── AnWellAppApp.swift          # 应用入口
├── ContentView.swift           # 主视图容器
├── Info.plist                  # 应用配置
└── Assets.xcassets/            # 资源文件
```

## 🔧 核心组件详解

### 1. 数据模型 (Models)

#### FamilyMember
```swift
struct FamilyMember {
    var id: UUID
    var name: String              // 姓名
    var role: MemberRole          // 角色（爷爷/奶奶等）
    var avatar: String            // 头像图标
    var phoneNumber: String?      // 电话号码
    var isEmergencyContact: Bool  // 是否紧急联系人
    var location: LocationInfo?   // 位置信息
}
```

#### ReminderTask
```swift
struct ReminderTask {
    var id: UUID
    var targetMember: UUID        // 提醒对象
    var title: String             // 标题
    var content: String           // 内容
    var icon: String              // 图标
    var time: Date                // 时间
    var recurrence: RecurrenceType // 重复类型
    var notificationMethod: NotificationMethod
    var isCompleted: Bool
}
```

#### RecurrenceType（重复类型）
```swift
enum RecurrenceType {
    case once                    // 一次性
    case daily                   // 每日
    case weekly(weekday: Int)    // 每周（1-7）
    case custom(days: [Int])     // 自定义多日
}
```

### 2. 视图模型 (ViewModel)

#### AppViewModel
主要职责：
- 管理应用状态（家庭成员、提醒任务）
- 处理业务逻辑（添加/删除提醒、完成任务）
- 协调服务调用（通知调度、位置更新）

```swift
class AppViewModel: ObservableObject {
    @Published var familyMembers: [FamilyMember]
    @Published var reminderTasks: [ReminderTask]
    @Published var activeReminder: ReminderTask?
    @Published var showEmergencyAlert: Bool
    @Published var isDarkMode: Bool
    
    // 核心方法
    func addReminder(_ task: ReminderTask)
    func deleteReminder(_ task: ReminderTask)
    func completeTask(_ task: ReminderTask)
    func triggerEmergencyAlert()
    func notifyEmergencyContacts()
}
```

### 3. 服务层 (Services)

#### NotificationManager
通知管理服务（单例模式）

```swift
class NotificationManager {
    static let shared = NotificationManager()
    
    // 请求通知权限
    func requestAuthorization(completion: @escaping (Bool) -> Void)
    
    // 调度提醒通知
    func scheduleReminder(for task: ReminderTask)
    
    // 取消通知
    func cancelReminder(for taskId: UUID)
}
```

**通知触发器类型：**
- 一次性：`UNCalendarNotificationTrigger` (repeats: false)
- 每日重复：`UNCalendarNotificationTrigger` (repeats: true, 只设置时分)
- 每周重复：`UNCalendarNotificationTrigger` (repeats: true, 设置weekday)
- 自定义多日：为每天创建独立的通知请求

### 4. 主题系统 (Theme)

#### AppTheme
统一的设计系统配置

```swift
struct AppTheme {
    // 颜色
    struct Colors {
        static let primaryBackground
        static let primaryText
        static let accentColor
        static let emergencyRed
        static let warningYellow
        static let safeGreen
    }
    
    // 字体（超大字体）
    struct Fonts {
        static let largeTitle = 72pt   // 大标题
        static let title = 48pt        // 标题
        static let headline = 28pt     // 小标题
        static let body = 24pt         // 正文
        static let caption = 20pt      // 辅助文字
    }
    
    // 间距
    struct Spacing {
        static let tiny = 8
        static let small = 16
        static let medium = 24
        static let large = 32
        static let extraLarge = 48
    }
}
```

## 🎨 UI 组件

### 1. 自定义按钮样式

#### LargeButtonStyle
```swift
struct LargeButtonStyle: ButtonStyle {
    var backgroundColor: Color
    var foregroundColor: Color
    var fontSize: CGFloat = 28
    
    // 特点：
    // - 超大字体
    // - 全宽按钮
    // - 点击缩放反馈
    // - 圆角设计
}
```

### 2. 任务卡片

#### TaskCardStyle
```swift
struct TaskCardStyle: ViewModifier {
    // 特点：
    // - 圆角卡片
    // - 阴影效果
    // - 自适应深色/浅色模式
}
```

## 🔔 通知系统实现

### 调度流程

```
用户添加提醒
      ↓
  AppViewModel
      ↓
NotificationManager
      ↓
UNUserNotificationCenter
      ↓
  系统通知队列
```

### 示例：每日提醒

```swift
// 每天 19:00 提醒吃药
var dateComponents = DateComponents()
dateComponents.hour = 19
dateComponents.minute = 0

let trigger = UNCalendarNotificationTrigger(
    dateMatching: dateComponents,
    repeats: true  // 每日重复
)
```

### 示例：每周提醒

```swift
// 每周三 16:00 提醒钢琴课
var dateComponents = DateComponents()
dateComponents.weekday = 4  // 4 = 周三 (1=周日)
dateComponents.hour = 16
dateComponents.minute = 0

let trigger = UNCalendarNotificationTrigger(
    dateMatching: dateComponents,
    repeats: true  // 每周重复
)
```

## 📱 界面交互流程

### 添加提醒流程

```
首页
 ↓
我的提醒
 ↓
点击"+"
 ↓
添加提醒表单
 ├─ 选择对象
 ├─ 选择图标
 ├─ 输入标题
 ├─ 输入内容
 ├─ 设置时间
 ├─ 选择重复类型
 └─ 设置提醒方式
 ↓
保存
 ↓
调度通知
 ↓
返回列表
```

### 提醒触发流程

```
系统通知时间到达
       ↓
  UNNotification
       ↓
应用内显示提醒界面
  (ReminderAlertView)
       ↓
  用户选择操作
   ├─ 知道了 → 标记完成
   └─ 求助家人 → 通知紧急联系人
```

### 紧急警报流程

```
触发紧急警报
  (测试/真实跌倒检测)
       ↓
  全屏红色界面
  + 警报音
  + 震动
       ↓
   倒计时 10秒
       ↓
   用户响应？
    ├─ 是 → 点击"我没事" → 取消警报
    └─ 否 → 倒计时结束 → 自动通知紧急联系人
```

## 🛠 开发指南

### 添加新的提醒类型

1. 修改 `ReminderTask.RecurrenceType` 枚举
2. 更新 `NotificationManager.scheduleReminder` 方法
3. 在 `AddReminderView` 添加 UI 选项

### 添加新的家庭成员角色

1. 修改 `FamilyMember.MemberRole` 枚举
2. 添加对应的图标 emoji
3. 在 `AddFamilyMemberView` 中会自动显示

### 自定义主题颜色

修改 `AppTheme.Colors`：
```swift
static let accentColor = Color.blue  // 改为你想要的颜色
```

### 调整字体大小

修改 `AppTheme.Fonts`：
```swift
static let body = Font.system(size: 32, weight: .regular)
```

## 🧪 测试建议

### 功能测试

1. **提醒功能**
   - 添加一次性提醒（1分钟后）
   - 添加每日提醒
   - 添加每周提醒
   - 验证通知触发

2. **紧急警报**
   - 进入设置 → 测试跌倒检测
   - 验证倒计时
   - 测试"我没事"按钮
   - 测试自动通知

3. **家人位置**
   - 添加多个家庭成员
   - 查看地图定位
   - 切换选中成员

4. **主题切换**
   - 切换深色/浅色模式
   - 检查所有界面的对比度

### UI 测试

- 在不同屏幕尺寸测试（iPhone SE / Pro Max）
- 测试横屏显示
- 验证字体大小是否足够大
- 检查按钮是否容易点击

## 🚀 未来扩展

### 数据持久化
当前使用内存存储，可扩展为：
- SwiftData / CoreData
- UserDefaults（轻量数据）
- CloudKit（云同步）

### 云端同步
```swift
// 使用 Firebase 或 Supabase
class CloudSyncService {
    func syncReminders()
    func syncFamilyMembers()
    func syncLocations()
}
```

### 真实跌倒检测
```swift
import CoreMotion

class FallDetectionService {
    let motionManager = CMMotionManager()
    
    func startMonitoring() {
        // 监听加速度计数据
        // 使用算法判断跌倒
    }
}
```

### 语音播报
```swift
import AVFoundation

class SpeechService {
    let synthesizer = AVSpeechSynthesizer()
    
    func speak(text: String) {
        // 语音播报提醒内容
    }
}
```

## 📊 性能优化

### 内存优化
- 使用 `@Published` 只发布必要的状态
- 大列表使用 `LazyVStack`
- 图片使用异步加载

### 通知优化
- 限制最大通知数量（系统限制64个）
- 定期清理过期通知
- 批量调度减少操作次数

### 电池优化
- 位置更新使用 `significantLocationChanges`
- 后台任务使用 `BackgroundTasks` framework
- 减少不必要的 UI 更新

## 🐛 常见问题

### Q: 通知不显示？
A: 检查：
1. Info.plist 配置
2. 通知权限授予
3. `UNCalendarNotificationTrigger` 时间设置

### Q: 界面显示异常？
A: 检查：
1. `@EnvironmentObject` 是否正确传递
2. `@Published` 属性是否正确更新
3. 预览代码是否提供 mock 数据

### Q: 编译错误？
A: 确保：
1. Xcode 版本 15.0+
2. 部署目标 iOS 17.0+
3. 所有文件已添加到 target

## 📚 参考资料

- [SwiftUI 官方文档](https://developer.apple.com/documentation/swiftui)
- [UserNotifications Framework](https://developer.apple.com/documentation/usernotifications)
- [MapKit 官方文档](https://developer.apple.com/documentation/mapkit)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

---

**Happy Coding!** 🎉

