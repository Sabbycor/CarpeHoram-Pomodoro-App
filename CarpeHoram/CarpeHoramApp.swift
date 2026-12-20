//
//  CarpeHoramApp.swift
//  CarpeHoram
//
//  Created by Sabrina Corrado on 20/12/2026.
//

import SwiftUI
import SwiftData

@main
struct CarpeHoramApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: FocusSession.self) // attiva swift Data - questa riga crea il database e lo rende disponibile a tutte le viste.
    }
}
