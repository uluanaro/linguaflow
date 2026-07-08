//
//  Persistence.swift
//  LinguaFlow
//
//  Created by uluana_roshina on 05.07.2026.
//
import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init() {
        container = NSPersistentContainer(name: "Model")
        container.loadPersistentStores { storeDescription, error in
            if let error {
                fatalError("Unresolved error \(error)")
            }
        }
    }
}
