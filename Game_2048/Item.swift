//
//  Item.swift
//  Game_2048
//
//  Created by   三木 on 2026/4/18.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
