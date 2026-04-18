//
//  GameView.swift
//  Game_2048
//
//  游戏主界面；包含标题、分数HUD、新游戏按钮和棋盘。

import SwiftUI

// ============ GameView 结构体 ============
// 游戏的主视图，负责整体布局和状态管理
// 支持 iPad 和 iPhone 不同布局
struct GameView: View {
    // @State 管理视图内部状态
    // viewModel 负责游戏核心逻辑和数据
    @State private var viewModel = GameViewModel()
    
    // 控制棋盘大小选择器的显示状态
    @State private var showBoardSizeSelector = false
    
    // 当前选中的棋盘大小
    @State private var selectedBoardSize = 4

    // body 计算属性：视图的主要内容
    var body: some View {
        // ZStack 层叠布局：背景、内容、遮罩
        ZStack {
            // 背景渐变：从顶部到底部的渐变色
            LinearGradient(
                gradient: Gradient(colors: [.bgGradientStart, .bgGradientEnd]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea() // 忽略安全区域，覆盖整个屏幕

            // GeometryReader：获取父视图尺寸信息
            GeometryReader { geometry in
                // 判断是否为 iPad 布局
                let isIPad = geometry.size.width > 700

                // 根据设备类型选择不同的布局
                if isIPad {
                    // iPad 布局：左侧控制面板 + 右侧棋盘
                    iPadLayoutView(
                        viewModel: viewModel,
                        showBoardSizeSelector: $showBoardSizeSelector
                    )
                } else {
                    // iPhone 布局：顶部控制面板 + 中间棋盘
                    iPhoneLayoutView(
                        viewModel: viewModel,
                        showBoardSizeSelector: $showBoardSizeSelector
                    )
                }
            }

            // 游戏结束遮罩：当游戏结束时显示
            if viewModel.gameOver {
                gameOverOverlay()
            }

            // 胜利遮罩：当达成 2048 时显示
            if viewModel.won {
                victoryOverlay()
            }

            // 棋盘大小选择器遮罩：点击相关按钮时显示
            if showBoardSizeSelector {
                boardSizeSelectorOverlay()
            }
        }
    }

    // 棋盘大小选择器遮罩
    private func boardSizeSelectorOverlay() -> some View {
        ZStack {
            // 半透明黑色背景
            Color.black.opacity(0.7)

            VStack(spacing: 20) {
                // 标题
                Text("选择棋盘大小")
                    .font(.titleFont)
                    .foregroundColor(.textLight)

                // 棋盘大小选项：4x4, 5x5, 6x6
                HStack(spacing: 20) {
                    // ForEach 循环创建按钮
                    // id: \.self 表示使用元素本身作为唯一标识符
                    ForEach([4, 5, 6], id: \.self) { size in
                        gameButton(title: "\(size)x\(size)") {
                            // 设置棋盘大小并关闭选择器
                            viewModel.setBoardSize(size)
                            showBoardSizeSelector = false
                        }
                    }
                }

                // 取消按钮
                gameButton(title: "取消") {
                    showBoardSizeSelector = false
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.boardBg)
            )
        }
        .ignoresSafeArea()
    }

    // 分数显示组件
    private func scoreHUD(title: String, value: Int) -> some View {
        VStack(spacing: 6) {
            // 标题（如"分数"、"最佳"）
            Text(title)
                .font(.subtitleFont)
                .foregroundColor(.textLight.opacity(0.8))
            
            // 分数值
            Text("\(value)")
                .font(.scoreFont)
                .foregroundColor(.textLight)
                // 分数变化时的动画效果
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: value)
                // 分数大于0时正常显示，否则缩小显示
                .scaleEffect(value > 0 ? 1.0 : 0.8)
                // 监听分数变化
                .onChange(of: value) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                        // 分数变化时的动画
                    }
                }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.boardBg)
        )
    }

    // 游戏按钮组件
    private func gameButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subtitleFont)
                .foregroundColor(.textDark)
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .background(
                    // 按钮渐变背景
                    LinearGradient(
                        gradient: Gradient(colors: [.buttonGradientStart, .buttonGradientEnd]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(8) // 圆角
                .shadow(radius: 4) // 阴影
        }
    }

    // 游戏结束遮罩
    private func gameOverOverlay() -> some View {
        ZStack {
            Color.black.opacity(0.7)

            VStack(spacing: 20) {
                Text("游戏结束!")
                    .font(.titleFont)
                    .foregroundColor(.textLight)
                Text("最终分数: \(viewModel.score)")
                    .font(.subtitleFont)
                    .foregroundColor(.textLight)
                gameButton(title: "再来一局") {
                    // 重新开始游戏
                    viewModel.startNewGame()
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.boardBg)
            )
        }
        .ignoresSafeArea()
    }

    // 胜利遮罩
    private func victoryOverlay() -> some View {
        ZStack {
            Color.black.opacity(0.7)
            VStack(spacing: 20) {
                Text("恭喜!")
                    .font(.titleFont)
                    .foregroundColor(.textLight)
                Text("你达成了 2048!")
                    .font(.subtitleFont)
                    .foregroundColor(.textLight)
                HStack(spacing: 20) {
                    gameButton(title: "再来一局") {
                        // 显示棋盘大小选择器
                        showBoardSizeSelector = true
                    }
                    gameButton(title: "继续游戏") {
                        // 继续当前游戏
                    }
                }
            }
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.boardBg)
            )
        }
        .ignoresSafeArea()
    }
}

// ============ iPad 布局视图 ============
// iPad 横屏布局：左侧控制面板，右侧棋盘
struct iPadLayoutView: View {
    // 接收 viewModel 和 showBoardSizeSelector 绑定
    var viewModel: GameViewModel
    var showBoardSizeSelector: Binding<Bool>

    var body: some View {
        GeometryReader { outerGeometry in
            HStack(spacing: 0) {
                // 左侧控制面板
                iPadControlView(
                    viewModel: viewModel,
                    showBoardSizeSelector: showBoardSizeSelector
                )
                // 占屏幕宽度的 30%
                .frame(width: outerGeometry.size.width * 0.3)
                .padding(.leading, 40)

                // 中间空白间隔
                Spacer()

                // 右侧棋盘区域
                VStack {
                    Spacer()
                    // 棋盘视图
                    BoardView(
                        board: viewModel.board,
                        previousBoard: viewModel.previousBoard,
                        direction: viewModel.lastDirection
                    ) { direction in
                        // 处理滑动方向
                        viewModel.move(direction: direction)
                    }
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.trailing, 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// ============ iPad 控制面板 ============
// iPad 左侧的控制面板，包含标题、分数和按钮
struct iPadControlView: View {
    var viewModel: GameViewModel
    var showBoardSizeSelector: Binding<Bool>

    var body: some View {
        VStack(spacing: 24) {
            // 游戏标题
            Text("2048")
                .font(.titleFont)
                .foregroundColor(.textLight)

            // 分数显示区域
            HStack(spacing: 16) {
                scoreHUD(title: "分数", value: viewModel.score)
                scoreHUD(title: "最佳", value: viewModel.bestScore)
            }

            // 按钮区域
            HStack(spacing: 16) {
                gameButton(title: "新游戏") {
                    // 显示棋盘大小选择器
                    showBoardSizeSelector.wrappedValue = true
                }
                gameButton(title: "撤销") {
                    // 撤销上一步
                    viewModel.undo()
                }
            }

            // 棋盘大小选择按钮
            gameButton(title: "棋盘: \(viewModel.boardSize)x\(viewModel.boardSize)") {
                showBoardSizeSelector.wrappedValue = true
            }
        }
    }

    // 分数显示组件（与主视图中的相同）
    private func scoreHUD(title: String, value: Int) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.subtitleFont)
                .foregroundColor(.textLight.opacity(0.8))
            Text("\(value)")
                .font(.scoreFont)
                .foregroundColor(.textLight)
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: value)
                .scaleEffect(value > 0 ? 1.0 : 0.8)
                .onChange(of: value) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                    }
                }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.boardBg)
        )
    }

    // 游戏按钮组件（与主视图中的相同）
    private func gameButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subtitleFont)
                .foregroundColor(.textDark)
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.buttonGradientStart, .buttonGradientEnd]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(8)
                .shadow(radius: 4)
        }
    }
}

// ============ iPhone 布局视图 ============
// iPhone 竖屏布局：顶部控制面板，中间棋盘
struct iPhoneLayoutView: View {
    var viewModel: GameViewModel
    var showBoardSizeSelector: Binding<Bool>

    var body: some View {
        VStack(spacing: 16) {
            // 顶部控制面板
            iPhoneControlView(
                viewModel: viewModel,
                showBoardSizeSelector: showBoardSizeSelector
            )

            // 棋盘视图
            BoardView(
                board: viewModel.board,
                previousBoard: viewModel.previousBoard,
                direction: viewModel.lastDirection
            ) { direction in
                viewModel.move(direction: direction)
            }
            .padding(.horizontal, 20)

            // 底部空白
            Spacer()
        }
    }
}

// ============ iPhone 控制面板 ============
// iPhone 顶部的控制面板，包含标题、分数和按钮
struct iPhoneControlView: View {
    var viewModel: GameViewModel
    var showBoardSizeSelector: Binding<Bool>

    var body: some View {
        VStack(spacing: 10) {
            // 游戏标题
            Text("2048")
                .font(.titleFont)
                .foregroundColor(.textLight)

            // 分数显示区域
            HStack(spacing: 20) {
                scoreHUD(title: "分数", value: viewModel.score)
                scoreHUD(title: "最佳", value: viewModel.bestScore)
            }
        }
        .padding(.top, 30)

        VStack(spacing: 16) {
            // 按钮区域
            HStack(spacing: 16) {
                gameButton(title: "新游戏") {
                    showBoardSizeSelector.wrappedValue = true
                }
                gameButton(title: "撤销") {
                    viewModel.undo()
                }
            }
            // 棋盘大小选择按钮
            gameButton(title: "棋盘: \(viewModel.boardSize)x\(viewModel.boardSize)") {
                showBoardSizeSelector.wrappedValue = true
            }
        }
        .padding(.horizontal, 20)
    }

    // 分数显示组件（与主视图中的相同）
    private func scoreHUD(title: String, value: Int) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.subtitleFont)
                .foregroundColor(.textLight.opacity(0.8))
            Text("\(value)")
                .font(.scoreFont)
                .foregroundColor(.textLight)
                .animation(.spring(response: 0.3, dampingFraction: 0.8), value: value)
                .scaleEffect(value > 0 ? 1.0 : 0.8)
                .onChange(of: value) {
                    withAnimation(.spring(response: 0.2, dampingFraction: 0.7)) {
                    }
                }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.boardBg)
        )
    }

    // 游戏按钮组件（与主视图中的相同）
    private func gameButton(title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subtitleFont)
                .foregroundColor(.textDark)
                .padding(.vertical, 12)
                .padding(.horizontal, 24)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: [.buttonGradientStart, .buttonGradientEnd]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(8)
                .shadow(radius: 4)
        }
    }
}

// ============ 预览 ============
// SwiftUI 预览功能，在 Xcode 中实时查看效果
#Preview {
    GameView()
}