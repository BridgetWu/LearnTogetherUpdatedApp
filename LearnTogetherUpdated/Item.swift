//
//  Item.swift
//  LearnTogetherUpdated
//
//  Created by Bridget Wu on 2026/7/22.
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
