//
//  Item.swift
//  AnWellApp
//
//  Created by 赖勇铨 on 2025/10/15.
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
