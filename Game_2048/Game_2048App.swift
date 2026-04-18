//
//  Game_2048App.swift
//  Game_2048
//
//  应用入口。

import SwiftUI

// ============ @main 属性 ============
// @main 是 Swift 5.3+ 引入的属性，标记应用的入口点
// Swift 会自动调用标记了 @main 的结构体的 main() 方法启动应用
// 取代了传统的 UIApplicationMain 或 NSApplicationMain
@main
// App 协议：SwiftUI 应用的根协议，所有 SwiftUI 应用都必须遵循此协议
struct Game_2048App: App {
    // body 是 App 协议要求的计算属性
    // 返回一个 Scene（场景）
    var body: some Scene {
        // WindowGroup 是 Scene 的默认实现，用于创建主窗口
        // 在 iOS/macOS 上，WindowGroup 创建一个或多个窗口
        WindowGroup {
            // WindowGroup 的内容视图
            // 这里使用 ContentView 作为根视图
            // ContentView 会进一步加载 GameView 显示游戏界面
            ContentView()
        }
    }
}