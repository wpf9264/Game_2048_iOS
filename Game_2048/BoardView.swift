//
//  BoardView.swift
//  Game_2048
//
//  4×4 游戏棋盘视图。

import SwiftUI

// ============ BoardView 结构体 ============
// 棋盘视图组件，负责渲染 4x4 的游戏网格和处理用户滑动手势
struct BoardView: View {
    // board: Board 是当前游戏棋盘的数据结构
    // let 声明常量，表示不可变的棋盘状态
    let board: Board
    
    // previousBoard: Board? 上一帧的棋盘状态，用于显示移动动画
    // 可选类型 Board?，可以是 Board 实例或 nil
    let previousBoard: Board?
    
    // direction: Direction? 最后一次滑动的方向
    let direction: Direction?
    
    // onMove: (Direction) -> Void 是一个闭包类型
    // (Direction) 表示接收一个 Direction 参数
    // -> Void 表示没有返回值
    // 类似于 Android 中的 Callback 或 JavaScript 中的事件处理函数
    let onMove: (Direction) -> Void

    // @State 私有状态，用于存储拖拽手势的起始点
    // CGPoint 是 Core Graphics 中的点类型，包含 x 和 y 坐标
    @State private var dragStart: CGPoint?

    var body: some View {
        // GeometryReader：几何阅读器，可以获取父视图提供的可用空间
        // { geometry in ... } 闭包接收几何信息
        GeometryReader { geometry in
            // min(geometry.size.width, geometry.size.height)
            // 计算宽高中较小者，确保棋盘是正方形
            // CGFloat 是 Core Graphics 浮点类型
            let boardSize = min(geometry.size.width, geometry.size.height)
            
            // 计算每个格子的尺寸
            // 公式：(棋盘尺寸 - 两侧内边距 - 格子间距 * (board.size - 1)) / board.size
            // CGFloat.boardPadding 和 CGFloat.cellSpacing 是 Theme.swift 中定义的常量
            let cellSize = (boardSize - CGFloat.boardPadding * 2 - CGFloat.cellSpacing * CGFloat(board.size - 1)) / CGFloat(board.size)

            // ZStack：层叠容器
            ZStack {
                // 棋盘背景 - 深色圆角矩形
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.boardBg)
                    // .padding() 添加内边距
                    .padding(CGFloat.boardPadding)

                // 动态网格 - 使用嵌套的 VStack 和 HStack
                // VStack：垂直布局
                VStack(spacing: CGFloat.cellSpacing) {
                    // ForEach：SwiftUI 的循环视图，类似于 ListView 或 RecyclerView
                    // 0..<board.size 表示根据棋盘大小动态生成
                    ForEach(0..<board.size, id: \.self) { row in
                        // HStack：水平布局
                        HStack(spacing: CGFloat.cellSpacing) {
                            ForEach(0..<board.size, id: \.self) { col in
                                // cellView 是下方定义的私有方法，返回单个格子的视图
                                cellView(at: (row, col), size: cellSize)
                            }
                        }
                    }
                }
                // 添加内边距
                .padding(CGFloat.boardPadding)
            }
            // 设置 ZStack 的尺寸为正方形
            .frame(width: boardSize, height: boardSize)
            // 使棋盘在可用空间内居中
            .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
            // .gesture() 附加手势识别器
            .gesture(
                // DragGesture：拖拽手势，用于识别用户的滑动方向
                // minimumDistance: 20 表示最小拖拽距离为 20 点
                DragGesture(minimumDistance: 20)
                    // .onEnded 是手势结束时的回调
                    .onEnded { value in
                        // getDirection(from:) 是下方定义的私有方法
                        // 根据拖拽的位移向量计算滑动方向
                        let direction = getDirection(from: value)
                        // 调用 onMove 闭包，通知上层处理滑动
                        onMove(direction)
                    }
            )
        }
    }

    // private func 私有方法，创建单个格子的视图
    // position: (row: Int, col: Int) 元组参数表示行列位置
    // size: CGFloat 表示格子尺寸
    // -> some View 返回遵循 View 协议的类型
    private func cellView(at position: (row: Int, col: Int), size: CGFloat) -> some View {
        // board[row, col] 使用 Board 的下标方法获取对应位置的值
        // 返回 Int? 类型（可选类型，可能是数字也可能是 nil）
        let value = board[position.row, position.col]

        return ZStack {
            // 空槽背景 - 每个格子位置的背景
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.emptyCell)

            // 如果该位置有数字（value 不为 nil），则显示 TileView
            // if let 是可选绑定，如果 value 不是 nil 则进入代码块
            if let value = value {
                TileView(
                    value: value,
                    position: position,
                    previousBoard: previousBoard,
                    direction: direction
                )
            }
        }
        // .frame 设置格子尺寸
        .frame(width: size, height: size)
    }

    // 根据拖拽手势计算滑动方向
    // DragGesture.Value 包含 translation（位移）和 startLocation（起始位置）
    private func getDirection(from gesture: DragGesture.Value) -> Direction {
        // horizontal 和 vertical 分别表示水平和垂直方向的位移
        let horizontal = gesture.translation.width
        let vertical = gesture.translation.height

        // 比较绝对值，判断是水平还是垂直滑动
        if abs(horizontal) > abs(vertical) {
            // 水平滑动：向右 > 0，向左 < 0
            return horizontal > 0 ? .right : .left
        } else {
            // 垂直滑动：向下 > 0，向上 < 0
            return vertical > 0 ? .down : .up
        }
    }
}

// ============ Preview 预览 ============
// SwiftUI 预览功能
#Preview {
    // 创建一个测试用的棋盘
    var board = Board(size: 4)
    // 设置几个测试值
    board[0, 0] = 2
    board[0, 1] = 4
    board[1, 0] = 8
    board[1, 1] = 16

    return BoardView(
        board: board,
        previousBoard: nil,
        direction: nil,
        // onMove: { _ in } 尾部闭包，忽略传入的方向参数
        onMove: { _ in }
    )
    // 设置预览尺寸
    .frame(width: 300, height: 300)
}

#Preview("5x5 Board") {
    // 创建一个 5x5 的测试棋盘
    var board = Board(size: 5)
    // 设置几个测试值
    board[0, 0] = 2
    board[0, 1] = 4
    board[1, 0] = 8
    board[1, 1] = 16

    return BoardView(
        board: board,
        previousBoard: nil,
        direction: nil,
        onMove: { _ in }
    )
    // 设置预览尺寸
    .frame(width: 300, height: 300)
}

#Preview("6x6 Board") {
    // 创建一个 6x6 的测试棋盘
    var board = Board(size: 6)
    // 设置几个测试值
    board[0, 0] = 2
    board[0, 1] = 4
    board[1, 0] = 8
    board[1, 1] = 16

    return BoardView(
        board: board,
        previousBoard: nil,
        direction: nil,
        onMove: { _ in }
    )
    // 设置预览尺寸
    .frame(width: 300, height: 300)
}