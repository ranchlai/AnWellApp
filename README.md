# 安好 (Anwell) - MVP

> 面向老人、家长、孩子的家庭信息/提醒共享工具

## 🎯 产品目标

- 提供周期性任务提醒、紧急警报、位置共享等基础能力
- 保证：简单、可靠、低干扰、无障碍
- 大字体、高对比度设计，适合老人使用

## ✨ 核心功能

### 1. 首页 / 待机界面
- ⏰ 大字显示时间 + 日期
- 📋 今日任务列表（仅显示 3-5 条）
- 🧭 底部导航：我的提醒、家人位置、家人、设置

### 2. 我的提醒
- 📅 提醒列表（今日任务 + 周计划）
- ➕ 添加提醒（对象、时间、内容、图标、重复类型）
- 🔔 支持周期性日程（一次性、每日、每周）
- ☁️ 家庭同步（未来功能）

### 3. 提醒触发
- 🟨 屏幕全亮 + 高对比度背景（黄色）
- 🔊 多模态提醒（提示音 + 震动 + 屏幕闪烁）
- ✅ 知道了 / 📞 求助家人按钮

### 4. 紧急警报（跌倒检测）
- 🔴 警报音 + 屏幕全红 + 震动
- ⏱️ 倒计时 10 秒
- 📞 自动通知紧急联系人
- 🚑 一键呼叫 120

### 5. 家人位置
- 📍 实时显示家庭成员位置
- 🗺️ 地图视图 + 状态标签（在家/在学校/在外出）
- 👤 点击成员查看详细位置信息

### 6. 家庭成员管理
- 👨‍👩‍👧‍👦 添加家人、设置角色
- ⭐ 设置紧急联系人
- 📞 一键拨打家人电话

## 🎨 UI/UX 特点

- **大字体**：所有文字均使用超大字体（20-72pt）
- **高对比度**：支持深色/浅色模式切换
- **超大按钮**：避免误触，易于点击
- **简洁界面**：信息分区清晰，避免过载

## 🛠 技术实现

### 架构
- **SwiftUI** - 现代化 UI 框架
- **MVVM** - 数据与视图分离
- **UserNotifications** - 本地通知系统

### 核心组件

#### 数据模型
- `FamilyMember` - 家庭成员
- `ReminderTask` - 提醒任务
- `LocationInfo` - 位置信息

#### 视图
- `HomeView` - 首页
- `ReminderListView` - 提醒列表
- `AddReminderView` - 添加提醒
- `ReminderAlertView` - 提醒触发界面
- `EmergencyAlertView` - 紧急警报
- `FamilyLocationView` - 家人位置
- `FamilyMembersView` - 家庭成员管理
- `SettingsView` - 设置

#### 服务
- `NotificationManager` - 通知管理
- `AppViewModel` - 应用状态管理

### 通知系统
- 使用 `UNCalendarNotificationTrigger` 实现周期性提醒
- 支持一次性、每日、每周、自定义多日重复

## 🚀 快速开始

### 环境要求
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### 运行项目
1. 打开 `AnWellApp.xcodeproj`
2. 选择目标设备（真机或模拟器）
3. 点击运行（⌘ + R）

### 权限配置
应用需要以下权限：
- **通知权限** - 用于提醒功能
- **位置权限** - 用于家人位置共享
- **运动权限** - 用于跌倒检测（未来功能）

## 📱 使用说明

### 添加提醒
1. 进入"我的提醒"页面
2. 点击右上角"+"按钮
3. 选择提醒对象、设置时间和内容
4. 选择重复类型（一次性/每日/每周）
5. 点击"保存"

### 测试跌倒检测
1. 进入"设置"页面
2. 点击"测试跌倒检测"
3. 在倒计时结束前点击"我没事"取消警报

### 查看家人位置
1. 进入"家人位置"页面
2. 点击顶部家庭成员头像
3. 地图会自动定位到该成员位置

## 🔮 未来规划

### MVP 之后
- ☁️ 云端同步（Firebase/Supabase）
- 🤖 真实跌倒检测（加速度计 + ML）
- 🗣️ 语音播报提醒
- 📊 健康数据统计
- 🌐 多设备同步

### 不包含
- ❌ 语音唤醒 / 语音输入
- ❌ 智能 NLP 解析
- ❌ 高级 AI 建议

## 📦 项目结构

```
AnWellApp/
├── Models/                 # 数据模型
│   ├── FamilyMember.swift
│   ├── ReminderTask.swift
├── ViewModels/            # 视图模型
│   └── AppViewModel.swift
├── Views/                 # 视图
│   ├── HomeView.swift
│   ├── ReminderListView.swift
│   ├── AddReminderView.swift
│   ├── ReminderAlertView.swift
│   ├── EmergencyAlertView.swift
│   ├── FamilyLocationView.swift
│   ├── FamilyMembersView.swift
│   └── SettingsView.swift
├── Services/              # 服务层
│   └── NotificationManager.swift
├── Theme/                 # 主题配置
│   └── AppTheme.swift
├── AnWellAppApp.swift     # 应用入口
├── ContentView.swift      # 主视图
└── Info.plist            # 配置文件
```

## 👥 贡献

欢迎提交 Issue 和 Pull Request！

## 📄 许可证

MIT License

---

**安好 (Anwell)** - 让家人更安心，让生活更安好 💙

