//
//  StudyTimerApp.swift
//  Pomodoros
//
//  Created by Alfred Hernandez on 4/10/26.
//

import CoreData
import SwiftUI
import UserNotifications

// View database
// /Users/dino/Library/Developer/CoreSimulator/Devices/5786BE1B-C9D8-4C86-8B2C-BEE290CFB27B/data/Containers/Data/Application/FDDFB1B9-9148-454D-AC3F-47E1C78C113E/Library/Application Support
@main
struct StudyTimerApp: App {
    // Initialized CoreData singleton
    // -> PersistenceController struct is called and constructs the Persistence Controller singleton
    // -> It then returns the singleton and saves it into the persistenceController
    let persistenceController = PersistenceController.shared
    
    init() {
        // requests notification authorization from the users iphone
        requestNotificationPermission()
    }
    
    // initializing the body of the app
    var body: some Scene {
        // targeting the main window container and initializing the root view
        WindowGroup {
            ContentView()
                // injects the viewContext into the environment
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
    
    
    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { success, error in
            if success {
                print("Permissions granted!")
            } else if let error = error {
                print(error.localizedDescription)
            }
        }
    }
}
