//
//  TileView.swift
//  Game_2048
//
//  数字方块视图；根据数值显示不同颜色和大小。

import SwiftUI
import Foundation

// ============ TileView 结构体 ============
// View 协议：SwiftUI 中所有视图都遵循此协议
// TileView 负责渲染单个数字方块的外观和动画
struct TileView: View {
    // let 声明常量，表示方块的数值（如 2, 4, 8, 16...）
    let value: Int
    
    // 位置坐标，元组类型 (row: Int, col: Int)
    // 元组是 Swift 中复合数据类型，可包含多个不同类型的值
    let position: (row: Int, col: Int)
    
    // previousBoard: Board? 是上一帧的棋盘状态，用于检测方块是否从其他位置移动过来
    // Board? 表示可选类型，可以是 Board 实例，也可以是 nil
    let previousBoard: Board?
    
    // direction: Direction? 表示最后滑动的方向，用于应用渐变动画效果
    let direction: Direction?

    // @State 属性包装器：标记视图私有的可变状态
    // CGFloat 是 Core Graphics 中的浮点类型，用于表示坐标、尺寸等
    // 缩放因子，控制方块出现时的放大动画
    @State private var scale: CGFloat = 0.8
    
    // opacity: Double 控制方块的透明度，0.0 表示完全透明，1.0 表示完全不透明
    @State private var opacity: Double = 0.0
    
    // showGradient: Bool 布尔类型，控制是否显示滑动时的渐变效果
    @State private var showGradient: Bool = false

    var body: some View {
        // ZStack：层叠容器，类似于 Android 的 FrameLayout
        // 背景和数字文本会层叠在一起显示
        ZStack {
            // RoundedRectangle：圆角矩形
            // cornerRadius: 8 表示圆角半径为 8 点
            // .fill(backgroundGradient) 用渐变色填充矩形
            // .shadow(radius: 4) 添加阴影效果
            RoundedRectangle(cornerRadius: 8)
                .fill(backgroundGradient)
                .shadow(radius: 4)

            // Text：文本视图，显示方块上的数字
            // Font.tileFont(for: value) 根据数字大小返回合适的字体
            // .foregroundColor(Color.textColor(for: value)) 根据数字返回文字颜色
            // .minimumScaleFactor(0.5) 当文字过大时允许缩小到原来的 50%
            // .lineLimit(1) 限制最多显示一行
            Text("\(value)")
                .font(Font.tileFont(for: value))
                .foregroundColor(Color.textColor(for: value))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        // 修饰符链：依次应用缩放、透明度和动画
        .scaleEffect(scale) // 缩放视图
        .opacity(opacity) // 设置透明度
        // .animation 修饰符：当 value 变化时自动触发动画
        // .spring(response: 0.3, dampingFraction: 0.8) 弹性动画，响应时间 0.3 秒，阻尼系数 0.8
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: value)
        // .onAppear 是视图出现时的回调，类似于 Android 的 onResume
        .onAppear {
            // 新方块生成时的出现动画
            // withAnimation 在闭包内执行动画
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                scale = 1.0 // 缩放到正常大小
                opacity = 1.0 // 完全不透明
            }
        }
        // .onChange(of: value) 监听 value 的变化，类似于 RxSwift 的 distinctUntilChanged
        // { _ in } 中的下划线表示闭包参数不在内部使用
        .onChange(of: value) { _ in
            // 方块合并时的缩放动画（先放大再缩小）
            withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                scale = 1.2 // 先放大到 1.2 倍
            }
            // .delay(0.1) 延迟 0.1 秒后执行
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8).delay(0.1)) {
                scale = 1.0 // 然后恢复到 1.0 倍
            }
        }
        // 监听 previousBoard 的变化，检测方块移动
        .onChange(of: previousBoard) { _ in
            // 当 previousBoard 变化时（玩家滑动棋盘）
            if let prevBoard = previousBoard, let dir = direction {
                // if let 是可选绑定，如果 previousBoard 和 direction 都不是 nil
                // isMovingFromOtherPosition 方法判断这个方块是否从其他位置移动过来
                if isMovingFromOtherPosition(previousBoard: prevBoard) {
                    // 开始渐变动画，模拟运动模糊效果
                    // .easeOut(duration: 0.2) 渐出动画，持续 0.2 秒
                    withAnimation(.easeOut(duration: 0.2)) {
                        showGradient = true
                        opacity = 0.5
                    }
                    withAnimation(.easeIn(duration: 0.15).delay(0.2)) {
                        opacity = 1.0
                    }
                    // DispatchQueue.main.asyncAfter 类似于 Handler.postDelayed
                    // 在 0.4 秒后将渐变效果关闭
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation(.easeOut(duration: 0.2)) {
                            showGradient = false
                        }
                    }
                }
            }
        }
    }

    // private var 是私有计算属性，类似 getter 方法
    // LinearGradient 是线性渐变类型
    private var backgroundGradient: LinearGradient {
        // Color.tileColor(for: value) 根据数字返回对应的颜色
        let baseColor = Color.tileColor(for: value)

        // 根据条件返回不同的渐变
        // 如果是移动过来的方块，显示方向性渐变效果
        if showGradient, let prevBoard = previousBoard, let dir = direction,
           isMovingFromOtherPosition(previousBoard: prevBoard) {
            // gradientForDirection 根据滑动方向返回不同的高亮渐变
            return gradientForDirection(dir, baseColor: baseColor)
        }

        // 默认返回纯色渐变（从 baseColor 到 baseColor 相当于纯色）
        return LinearGradient(
            colors: [baseColor, baseColor],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // private func 私有方法，判断方块是否从其他位置移动过来
    // 遍历整个棋盘，如果在其他位置找到相同值的方块，说明发生了移动
    private func isMovingFromOtherPosition(previousBoard: Board) -> Bool {
        // 首先检查当前位置在上一个棋盘是否已经是这个值
        // 如果是，说明没有移动（原地合并）
        if let previousValue = previousBoard[position.row, position.col], previousValue == value {
            return false
        }

        // 遍历整个棋盘查找相同值的方块
        // 0..<4 是范围表达式，表示 [0, 4)，即 0, 1, 2, 3
        for row in 0..<4 {
            for col in 0..<4 {
                if let prevValue = previousBoard[row, col], prevValue == value {
                    return true // 找到了，说明方块发生了移动
                }
            }
        }
        return false
    }

    // 根据滑动方向生成不同的渐变效果
    private func gradientForDirection(_ direction: Direction, baseColor: Color) -> LinearGradient {
        // adjustBrightness 生成一个稍亮的颜色用于渐变效果
        let lighterColor = adjustBrightness(of: baseColor, by: 0.2)

        // switch 是多分支选择，类似于其他语言的 switch-case
        // 每个 case 不需要 break（Swift 自动 break）
        switch direction {
        case .left:
            // 从右到左的渐变
            return LinearGradient(
                colors: [baseColor, lighterColor],
                startPoint: .leading, // 左边
                endPoint: .trailing  // 右边
            )
        case .right:
            // 从左到右的渐变
            return LinearGradient(
                colors: [lighterColor, baseColor],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .up:
            // 从下到上的渐变
            return LinearGradient(
                colors: [baseColor, lighterColor],
                startPoint: .top,
                endPoint: .bottom
            )
        case .down:
            // 从上到下的渐变
            return LinearGradient(
                colors: [lighterColor, baseColor],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    // 调整颜色亮度的方法
    // 由于 SwiftUI 的 Color 没有直接的亮度调整，使用预定义的高亮色
    private func adjustBrightness(of color: Color, by amount: CGFloat) -> Color {
        // switch 语句，根据不同的方块数值返回对应的高亮色
        // Swift 的 switch 必须穷举所有可能性，所以有 default 分支
        switch value {
        case 2: return Color(red: 0.95, green: 0.9, blue: 0.8)
        case 4: return Color(red: 0.9, green: 0.85, blue: 0.7)
        case 8: return Color(red: 1.0, green: 0.7, blue: 0.45)
        case 16: return Color(red: 1.0, green: 0.55, blue: 0.35)
        case 32: return Color(red: 1.0, green: 0.45, blue: 0.35)
        case 64: return Color(red: 0.95, green: 0.35, blue: 0.25)
        case 128: return Color(red: 1.0, green: 0.9, blue: 0.45)
        case 256: return Color(red: 1.0, green: 0.9, blue: 0.35)
        case 512: return Color(red: 1.0, green: 0.9, blue: 0.25)
        case 1024: return Color(red: 1.0, green: 0.9, blue: 0.15)
        case 2048: return Color(red: 1.0, green: 0.9, blue: 0.05)
        default: return color
        }
    }
}

// ============ Preview 预览 ============
// #Preview 宏：SwiftUI 预览功能，可以在 Xcode 画布中实时查看
#Preview {
    // VStack：垂直布局容器
    VStack(spacing: 10) {
        // 传入不同 value 的 TileView，展示不同数字的样式
        TileView(value: 2, position: (0, 0), previousBoard: nil, direction: nil)
        TileView(value: 4, position: (0, 1), previousBoard: nil, direction: nil)
        TileView(value: 8, position: (0, 2), previousBoard: nil, direction: nil)
        TileView(value: 16, position: (0, 3), previousBoard: nil, direction: nil)
        TileView(value: 32, position: (1, 0), previousBoard: nil, direction: nil)
        TileView(value: 64, position: (1, 1), previousBoard: nil, direction: nil)
        TileView(value: 128, position: (1, 2), previousBoard: nil, direction: nil)
        TileView(value: 256, position: (1, 3), previousBoard: nil, direction: nil)
        TileView(value: 512, position: (2, 0), previousBoard: nil, direction: nil)
        TileView(value: 1024, position: (2, 1), previousBoard: nil, direction: nil)
        TileView(value: 2048, position: (2, 2), previousBoard: nil, direction: nil)
    }
    // .frame 设置视图的固定尺寸
    .frame(width: 80, height: 80)
}