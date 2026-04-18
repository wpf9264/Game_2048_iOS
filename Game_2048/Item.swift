//
//  Item.swift
//  Game_2048
//
//  SwiftData 模型示例（预留）。

import Foundation
import SwiftData

// ============ @Model 宏 ============
// @Model 是 SwiftData 框架的宏，用于声明数据模型类
// SwiftData 是 Apple 推荐的本地数据持久化方案（iOS 17+）
// 类似于 Room（Android）或 Core Data，但更现代化
@Model
// final 关键字：防止被继承
final class Item {
    // var 声明可变属性
    // Date 是日期类型，类似于 Java 的 java.util.Date 或 Kotlin 的 java.time.LocalDateTime
    var timestamp: Date

    // 构造器
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}

// 注意：此文件在当前项目中未实际使用，可能是模板代码或预留示例