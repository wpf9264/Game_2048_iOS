//
//  ContentView.swift
//  Game_2048
//
//  游戏主界面入口。

import SwiftUI

// ============ ContentView 结构体 ============
// SwiftUI 应用的根视图
// ContentView 通常作为 WindowGroup 的内容，是整个应用视图层级结构的根节点
struct ContentView: View {
    var body: some View {
        // 直接返回 GameView 作为内容
        // 这里可以看作是应用视图的入口点
        GameView()
    }
}

// ============ Preview 预览 ============
#Preview {
    ContentView()
}