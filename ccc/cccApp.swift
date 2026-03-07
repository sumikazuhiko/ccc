//
//  cccApp.swift
//  ccc
//
//  Created by 鷲見和彦 on 2026/03/07.
//

import SwiftUI
import CoreData

@main
struct cccApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
