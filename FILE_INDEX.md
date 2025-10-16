# 安好 (Anwell) - 文件索引

## 📂 项目结构概览

```
AnWellApp/
├── 📄 文档文件 (6个)
├── 📱 应用代码 (15个 Swift 文件)
├── 🎨 资源文件
└── ⚙️ 配置文件
```

---

## 📄 文档文件

| 文件 | 描述 | 行数 | 用途 |
|------|------|------|------|
| **README.md** | 项目介绍和概览 | ~200 | 了解项目 |
| **QUICKSTART.md** | 5分钟快速上手 | ~200 | 快速开始 |
| **USAGE_GUIDE.md** | 详细使用指南 | ~400 | 学习使用 |
| **DEVELOPMENT.md** | 开发者文档 | ~500 | 学习开发 |
| **FEATURES.md** | 功能特性清单 | ~400 | 了解功能 |
| **PROJECT_SUMMARY.md** | 项目完成总结 | ~350 | 项目全貌 |
| **FILE_INDEX.md** | 文件索引（本文档） | - | 快速查找 |

### 📖 阅读顺序建议

#### 👥 终端用户
```
1. README.md          → 了解项目是什么
2. QUICKSTART.md      → 快速上手体验
3. USAGE_GUIDE.md     → 深入学习使用
```

#### 👨‍💻 开发者
```
1. README.md          → 了解项目背景
2. PROJECT_SUMMARY.md → 了解完成情况
3. DEVELOPMENT.md     → 学习技术实现
4. FEATURES.md        → 了解功能清单
5. FILE_INDEX.md      → 快速查找文件
```

#### 📊 产品经理
```
1. PROJECT_SUMMARY.md → 项目完成总结
2. FEATURES.md        → 功能完整清单
3. README.md          → 产品定位
```

---

## 📱 应用代码文件

### 🗂️ 按目录组织

```
AnWellApp/
│
├── 📦 Models/ (数据模型层)
│   ├── FamilyMember.swift         家庭成员模型
│   └── ReminderTask.swift         提醒任务模型
│
├── 🧠 ViewModels/ (视图模型层)
│   └── AppViewModel.swift         应用状态管理
│
├── 🎨 Views/ (视图层)
│   ├── HomeView.swift             首页
│   ├── ReminderListView.swift     提醒列表
│   ├── AddReminderView.swift      添加提醒
│   ├── ReminderAlertView.swift    提醒触发界面
│   ├── EmergencyAlertView.swift   紧急警报
│   ├── FamilyLocationView.swift   家人位置
│   ├── FamilyMembersView.swift    家庭成员管理
│   └── SettingsView.swift         设置
│
├── 🔧 Services/ (服务层)
│   └── NotificationManager.swift  通知管理服务
│
├── 🎨 Theme/ (主题配置)
│   └── AppTheme.swift             主题系统
│
├── 🚀 应用入口
│   ├── AnWellAppApp.swift         应用入口
│   └── ContentView.swift          主视图容器
│
└── ⚙️ 配置文件
    ├── Info.plist                 应用配置
    └── AnWellApp.entitlements     权限配置
```

### 📊 文件详情表

#### 数据模型层 (Models/)

| 文件 | 行数 | 描述 | 关键类型 |
|------|------|------|----------|
| **FamilyMember.swift** | ~100 | 家庭成员模型 | `FamilyMember`, `LocationInfo`, `MemberRole` |
| **ReminderTask.swift** | ~130 | 提醒任务模型 | `ReminderTask`, `RecurrenceType`, `NotificationMethod` |

#### 视图模型层 (ViewModels/)

| 文件 | 行数 | 描述 | 关键方法 |
|------|------|------|----------|
| **AppViewModel.swift** | ~100 | 应用状态管理 | `addReminder()`, `deleteReminder()`, `completeTask()`, `triggerEmergencyAlert()` |

#### 视图层 (Views/)

| 文件 | 行数 | 描述 | 主要组件 |
|------|------|------|----------|
| **HomeView.swift** | ~200 | 首页/待机界面 | 时钟、日期、任务列表、导航按钮 |
| **ReminderListView.swift** | ~150 | 提醒列表页面 | 今日任务、周计划、任务卡片 |
| **AddReminderView.swift** | ~250 | 添加提醒表单 | 成员选择、图标选择、时间设置、重复类型 |
| **ReminderAlertView.swift** | ~120 | 提醒触发界面 | 全屏黄色、闪烁、多模态反馈 |
| **EmergencyAlertView.swift** | ~150 | 紧急警报界面 | 全屏红色、倒计时、紧急按钮 |
| **FamilyLocationView.swift** | ~200 | 家人位置页面 | 地图视图、成员标注、位置详情 |
| **FamilyMembersView.swift** | ~180 | 成员管理页面 | 成员列表、添加成员、角色选择 |
| **SettingsView.swift** | ~80 | 设置页面 | 主题切换、跌倒检测测试 |

#### 服务层 (Services/)

| 文件 | 行数 | 描述 | 关键方法 |
|------|------|------|----------|
| **NotificationManager.swift** | ~120 | 通知管理服务 | `requestAuthorization()`, `scheduleReminder()`, `cancelReminder()` |

#### 主题配置 (Theme/)

| 文件 | 行数 | 描述 | 关键配置 |
|------|------|------|----------|
| **AppTheme.swift** | ~100 | 主题系统 | `Colors`, `Fonts`, `Spacing`, `CornerRadius` |

#### 应用入口

| 文件 | 行数 | 描述 | 作用 |
|------|------|------|------|
| **AnWellAppApp.swift** | ~30 | 应用入口 | 初始化 ViewModel、请求权限 |
| **ContentView.swift** | ~30 | 主视图容器 | 集成主视图和覆盖层 |

---

## 🔍 快速查找

### 按功能查找

#### 🔔 提醒相关
- 数据模型: `Models/ReminderTask.swift`
- 列表视图: `Views/ReminderListView.swift`
- 添加界面: `Views/AddReminderView.swift`
- 触发界面: `Views/ReminderAlertView.swift`
- 通知服务: `Services/NotificationManager.swift`

#### 👨‍👩‍👧‍👦 家人相关
- 数据模型: `Models/FamilyMember.swift`
- 位置视图: `Views/FamilyLocationView.swift`
- 成员管理: `Views/FamilyMembersView.swift`

#### 🚨 紧急功能
- 警报界面: `Views/EmergencyAlertView.swift`
- 触发逻辑: `ViewModels/AppViewModel.swift`

#### 🎨 UI/主题
- 主题配置: `Theme/AppTheme.swift`
- 首页设计: `Views/HomeView.swift`
- 设置页面: `Views/SettingsView.swift`

### 按关键字查找

| 关键字 | 相关文件 |
|--------|----------|
| **通知** | NotificationManager.swift, ReminderTask.swift, Info.plist |
| **地图** | FamilyLocationView.swift, FamilyMember.swift |
| **主题** | AppTheme.swift, SettingsView.swift |
| **权限** | Info.plist, AnWellApp.entitlements, AnWellAppApp.swift |
| **动画** | ReminderAlertView.swift, EmergencyAlertView.swift |
| **数据** | FamilyMember.swift, ReminderTask.swift, AppViewModel.swift |

---

## 📊 代码统计

### 总体统计
```
类型              文件数    代码行数    占比
────────────────────────────────────────
Models            2         ~230       11%
ViewModels        1         ~100       5%
Views             8         ~1,330     66%
Services          1         ~120       6%
Theme             1         ~100       5%
Entry             2         ~60        3%
Config            2         ~80        4%
────────────────────────────────────────
总计              17        ~2,020     100%
```

### 视图文件统计
```
文件                          行数    UI元素数
─────────────────────────────────────────────
HomeView.swift                ~200    6个区域
ReminderListView.swift        ~150    3个组件
AddReminderView.swift         ~250    8个表单区
ReminderAlertView.swift       ~120    5个元素
EmergencyAlertView.swift      ~150    6个元素
FamilyLocationView.swift      ~200    4个组件
FamilyMembersView.swift       ~180    3个组件
SettingsView.swift            ~80     3个区域
```

---

## 🎨 资源文件

```
Assets.xcassets/
├── AccentColor.colorset/
│   └── Contents.json         # 强调色配置
├── AppIcon.appiconset/
│   └── Contents.json         # 应用图标
└── Contents.json             # 资源清单
```

### 资源说明
- **AccentColor**: 应用主题色（蓝色系）
- **AppIcon**: 应用图标（需自定义）
- 可扩展添加: 图片、颜色集、数据资源等

---

## ⚙️ 配置文件

### Info.plist
```xml
权限配置:
├── UIBackgroundModes              后台模式
│   ├── remote-notification       远程通知
│   └── location                  位置更新
├── NSLocationWhenInUseUsageDescription        位置权限（使用时）
├── NSLocationAlwaysAndWhenInUseUsageDescription  位置权限（始终）
├── NSLocationAlwaysUsageDescription           位置权限（始终-兼容）
└── NSMotionUsageDescription                   运动数据权限
```

### AnWellApp.entitlements
```xml
权限能力:
└── (待扩展: HealthKit, Push Notifications 等)
```

---

## 🔧 开发工具文件

```
项目配置:
├── AnWellApp.xcodeproj/          Xcode 项目文件
│   ├── project.pbxproj          项目配置
│   └── xcuserdata/              用户数据
└── .gitignore                    Git 忽略文件（推荐添加）
```

---

## 📝 推荐的 .gitignore

```gitignore
# Xcode
xcuserdata/
*.xcuserstate
*.xcworkspace/xcuserdata/

# Build
build/
DerivedData/
*.ipa

# CocoaPods
Pods/

# Swift Package Manager
.swiftpm/
.build/

# macOS
.DS_Store
```

---

## 🎯 文件关系图

### 数据流向
```
User Interaction
      ↓
  Views
      ↓
  ViewModel
      ↓
  Models / Services
      ↓
  System (Notifications, Location)
```

### 依赖关系
```
Views → ViewModel → Models
Views → Theme
ViewModel → Services → Models
Services → System Frameworks
```

---

## 🔍 常见任务快速指引

### 修改 UI 样式
1. 修改主题: `Theme/AppTheme.swift`
2. 修改字体大小: `AppTheme.Fonts`
3. 修改颜色: `AppTheme.Colors`

### 添加新功能
1. 创建数据模型: `Models/`
2. 更新 ViewModel: `ViewModels/AppViewModel.swift`
3. 创建视图: `Views/`
4. 添加导航: `Views/HomeView.swift`

### 修改通知逻辑
1. 通知调度: `Services/NotificationManager.swift`
2. 通知触发: `Views/ReminderAlertView.swift`
3. 通知权限: `Info.plist`

### 调整示例数据
1. 家庭成员: `Models/FamilyMember.swift` - `sampleMembers`
2. 提醒任务: `Models/ReminderTask.swift` - `sampleTasks`

---

## 📞 需要帮助？

### 找不到文件？
使用本文档的"按功能查找"或"按关键字查找"部分

### 不知道从哪开始？
查看 [QUICKSTART.md](QUICKSTART.md)

### 想深入了解？
查看 [DEVELOPMENT.md](DEVELOPMENT.md)

### 有问题反馈？
创建 GitHub Issue 或查看项目文档

---

## ✅ 文件完整性检查清单

- [x] 15 个 Swift 源文件
- [x] 6 个文档文件
- [x] 2 个配置文件
- [x] 资源文件目录
- [x] 项目文件
- [x] README 完整
- [x] 所有文档齐全
- [x] 零编译错误

---

<div align="center">

## 🎉 文件索引完成！

**总计**: 15 个代码文件 + 6 个文档 + 配置文件

项目结构清晰，文档完善，随时可用！

[返回 README](README.md) | [快速开始](QUICKSTART.md) | [项目总结](PROJECT_SUMMARY.md)

---

*AnWell - 2025*

</div>

