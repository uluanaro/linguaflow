//
//  LinguaFlowApp.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 17.06.2026.
//

import SwiftUI
import CoreData

@main
struct LinguaFlowApp: App {
    
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView().environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
