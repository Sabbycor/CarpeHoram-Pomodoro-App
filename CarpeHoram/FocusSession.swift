//
//  DataCharts.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 21/12/2026.
//

import Foundation
import SwiftData

@Model
//trasforma la classe in un oggetto che SwiftData sa salvare su disco.

class FocusSession {
    var date: Date
    var durationMinutes: Int
    var type: String   //"focus", "shortBreak", "longBreak"

    init(date: Date = .now, durationMinutes: Int, type: String) {
        self.date = date
        self.durationMinutes = durationMinutes
        self.type = type
    }
}
