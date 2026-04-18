//
//  Theme.swift
//  Game_2048
//
//  设计 Token：颜色、字体、间距等。

import SwiftUI

// ============ Color 扩展 ============
// extension 声明扩展，为现有类型添加新功能
// 类似于 Kotlin 的 extension functions 或 TypeScript 的 interface merging
extension Color {
    // 背景渐变色
    // Color(red:green:blue:) 创建 RGB 颜色，每个分量范围 0.0~1.0
    // static let 声明类型属性，类似 Java/C# 的 static final 字段
    static let bgGradientStart = Color(red: 0.1, green: 0.1, blue: 0.2)    // 深蓝紫色
    static let bgGradientEnd = Color(red: 0.05, green: 0.05, blue: 0.15)  // 更深的蓝紫色

    // 棋盘背景色
    static let boardBg = Color(red: 0.15, green: 0.15, blue: 0.25).opacity(0.8)

    // 空槽背景色（棋盘上没数字的格子）
    static let emptyCell = Color(red: 0.2, green: 0.2, blue: 0.3).opacity(0.5)

    // 数字块颜色 - 从浅到深，对应 2, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048
    // 早期数字用暖色调（橙黄色），后期数字用冷色调（蓝绿色）
    static let tile2 = Color(red: 0.9, green: 0.85, blue: 0.75)    // 浅米色
    static let tile4 = Color(red: 0.85, green: 0.8, blue: 0.65)   // 深米色
    static let tile8 = Color(red: 0.95, green: 0.65, blue: 0.4)   // 橙色
    static let tile16 = Color(red: 0.95, green: 0.5, blue: 0.3)    // 深橙色
    static let tile32 = Color(red: 0.95, green: 0.4, blue: 0.3)    // 红色
    static let tile64 = Color(red: 0.9, green: 0.3, blue: 0.2)      // 深红色
    static let tile128 = Color(red: 0.95, green: 0.85, blue: 0.4)  // 黄绿色
    static let tile256 = Color(red: 0.95, green: 0.85, blue: 0.3)  // 深黄绿色
    static let tile512 = Color(red: 0.95, green: 0.85, blue: 0.2)  // 蓝绿色
    static let tile1024 = Color(red: 0.95, green: 0.85, blue: 0.1) // 深蓝绿色
    static let tile2048 = Color(red: 0.95, green: 0.85, blue: 0.0) // 金色

    // 文本颜色
    static let textDark = Color(red: 0.1, green: 0.1, blue: 0.2)    // 深色文字（用于浅色方块）
    static let textLight = Color(red: 0.9, green: 0.9, blue: 0.95)  // 浅色文字（用于深色方块）

    // 按钮渐变色
    static let buttonGradientStart = Color(red: 0.95, green: 0.7, blue: 0.3)  // 浅橙色
    static let buttonGradientEnd = Color(red: 0.85, green: 0.5, blue: 0.1)      // 深橙色

    // tileColor 根据数字返回对应颜色
    // 类似于其他语言的静态方法或单例方法
    static func tileColor(for value: Int) -> Color {
        // switch 匹配不同数值
        switch value {
        case 2: return .tile2
        case 4: return .tile4
        case 8: return .tile8
        case 16: return .tile16
        case 32: return .tile32
        case 64: return .tile64
        case 128: return .tile128
        case 256: return .tile256
        case 512: return .tile512
        case 1024: return .tile1024
        case 2048: return .tile2048
        // default 处理所有其他情况（更大数字或边界情况）
        default: return .emptyCell
        }
    }

    // textColor 根据数字返回文字颜色
    // 规则：数字 <= 4 用深色文字，> 4 用浅色文字
    // 因为小数字的方块颜色浅，需要深色文字保证可读性
    static func textColor(for value: Int) -> Color {
        return value <= 4 ? .textDark : .textLight
    }
}

// ============ Font 扩展 ============
extension Font {
    // 系统字体定义
    // Font.system(size:weight:) 创建系统字体
    // size: 字体大小（磅）
    // weight: 字体粗细（bold, medium, regular 等）
    static let titleFont = Font.system(size: 36, weight: .bold)       // 标题字体
    static let subtitleFont = Font.system(size: 18, weight: .medium)   // 副标题字体
    static let scoreFont = Font.system(size: 24, weight: .bold)        // 分数字体
    static let tileFont = Font.system(size: 32, weight: .bold)         // 方块数字字体（默认）

    // tileFont 根据数字大小返回合适的字体尺寸
    // 数字越大，字体需要越小以适应方块
    static func tileFont(for value: Int) -> Font {
        switch value {
        // 0..<100 表示范围 [0, 100)，即 0~99
        case 0..<100: return Font.system(size: 32, weight: .bold)
        case 100..<1000: return Font.system(size: 28, weight: .bold)
        case 1000..<10000: return Font.system(size: 24, weight: .bold)
        // default 处理 >= 10000 的情况
        default: return Font.system(size: 20, weight: .bold)
        }
    }
}

// ============ CGFloat 扩展 ============
// CGFloat 是 Core Graphics 中的浮点类型，用于尺寸和坐标
extension CGFloat {
    // 棋盘内边距
    static let boardPadding: CGFloat = 16
    
    // 格子之间的间距
    static let cellSpacing: CGFloat = 8
    
    // 按钮高度
    static let buttonHeight: CGFloat = 44
    
    // 分数 HUD 高度
    static let scoreHUDHeight: CGFloat = 60
}