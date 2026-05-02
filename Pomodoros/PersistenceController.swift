//
//  PersistenceController.swift
//  Pomodoros
//
//  Created by Brandon Cloutier on 4/20/26.
//

import CoreData


// Singleton pattern. Generated once and used throughout application
struct PersistenceController {
    // Creates the singleton and binds it to the shared attribute
    static let shared = PersistenceController()
    
    // Defines a container variable
    let container: NSPersistentContainer
    
    // Initializes PersistenceController
    init() {
        // 1. Looks at the Pomodoros.xcdatamodeld in the bundle and reads the schemas from it
        // 2. Schemas are used to build the Core Data stack
        // 3. Core Data stack is the framework machinery that knows how to talk to the database
        container = NSPersistentContainer(name: "Pomodoros")

        // Initializes connect to the SQLite data
        // -> if its the first time being ran the SQLite database is created
        container.loadPersistentStores { _, error in
            if let error = error {
                fatalError("Core Data failed: \(error)")
            }
        }
    }
}
