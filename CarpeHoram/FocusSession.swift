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
    var type: String

    init(date: Date = .now, durationMinutes: Int, type: String) {
        self.date = date
        self.durationMinutes = durationMinutes
        self.type = type
    }
}

@MainActor
enum FocusSessionStore {
    static func saveLastCompletedSession(
        from viewModel: ViewModel,
        in context: ModelContext
    ) throws {
        let session = FocusSession(
            durationMinutes: viewModel.lastCompletedSessionDuration,
            type: viewModel.lastCompletedSessionType
        )
        context.insert(session)
        try context.save()
    }
}
