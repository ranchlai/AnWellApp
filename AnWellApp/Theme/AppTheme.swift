//
//  AppTheme.swift
//  AnWellApp
//
//  应用主题配置 - 大字体、高对比度
//

import SwiftUI

struct AppTheme {
    // 颜色配置
    struct Colors {
        static let primaryBackground = Color("PrimaryBackground")
        static let secondaryBackground = Color("SecondaryBackground")
        static let primaryText = Color("PrimaryText")
        static let secondaryText = Color("SecondaryText")
        static let accentColor = Color("AccentColor")
        static let emergencyRed = Color.red
        static let warningYellow = Color.yellow
        static let safeGreen = Color.green
        
        // 动态颜色（支持深色/浅色模式）
        static func background(isDark: Bool) -> Color {
            isDark ? Color.black : Color.white
        }
        
        static func text(isDark: Bool) -> Color {
            isDark ? Color.white : Color.black
        }
        
        static func cardBackground(isDark: Bool) -> Color {
            isDark ? Color(white: 0.15) : Color(white: 0.95)
        }
    }
    
    // 字体配置 - 超大字体
    struct Fonts {
        static let largeTitle = Font.system(size: 72, weight: .bold)
        static let title = Font.system(size: 48, weight: .semibold)
        static let title2 = Font.system(size: 36, weight: .semibold)
        static let headline = Font.system(size: 28, weight: .medium)
        static let body = Font.system(size: 24, weight: .regular)
        static let caption = Font.system(size: 20, weight: .regular)
    }
    
    // 间距配置
    struct Spacing {
        static let tiny: CGFloat = 8
        static let small: CGFloat = 16
        static let medium: CGFloat = 24
        static let large: CGFloat = 32
        static let extraLarge: CGFloat = 48
    }
    
    // 圆角配置
    struct CornerRadius {
        static let small: CGFloat = 12
        static let medium: CGFloat = 20
        static let large: CGFloat = 28
    }
}

// 自定义按钮样式 - 超大按钮
struct LargeButtonStyle: ButtonStyle {
    var backgroundColor: Color
    var foregroundColor: Color
    var fontSize: CGFloat = 28
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: fontSize, weight: .semibold))
            .foregroundColor(foregroundColor)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(backgroundColor)
            .cornerRadius(AppTheme.CornerRadius.medium)
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: configuration.isPressed)
    }
}

// 任务卡片样式
struct TaskCardStyle: ViewModifier {
    var isDark: Bool
    
    func body(content: Content) -> some View {
        content
            .padding(AppTheme.Spacing.medium)
            .background(AppTheme.Colors.cardBackground(isDark: isDark))
            .cornerRadius(AppTheme.CornerRadius.medium)
            .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func taskCardStyle(isDark: Bool) -> some View {
        modifier(TaskCardStyle(isDark: isDark))
    }
}

