//
//  StudyTimerApp.swift
//  Pomodoros
//
//  Created by Alfred Hernandez on 4/10/26.
//

import CoreData
import SwiftUI
import UserNotifications

@main
struct StudyTimerApp: App {
    let persistenceController = PersistenceController.shared
    
    init() {
        requestNotificationPermission()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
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
