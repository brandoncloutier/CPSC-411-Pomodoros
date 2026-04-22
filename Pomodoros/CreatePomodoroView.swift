//
//  CreatePomodoroView.swift
//  Pomodoros
//
//  Created by Brandon Cloutier on 4/20/26.
//

import SwiftUI
import CoreData

struct CreatePomodoroView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var studyMinutes = 25
    @State private var breakMinutes = 5
    @State private var cycles = 4
    
    var body: some View {
        Form {
            TextField("Name", text: $name)
            
            Stepper("Study: \(studyMinutes) min", value: $studyMinutes, in: 1...120)
            Stepper("Break: \(breakMinutes) min", value: $breakMinutes, in: 1...60)
            Stepper("Cycles: \(cycles)", value: $cycles, in: 1...20)
            
            Button("Add") {
                saveConfiguration()
            }
            .disabled(name.isEmpty)
        }
        .navigationTitle("Create Pomodoro")
    }
    
    private func saveConfiguration() {
        let newConfig = PomodoroConfiguration(context: viewContext)
        newConfig.name = name
        newConfig.studyMinutes = Int16(studyMinutes)
        newConfig.breakMinutes = Int16(breakMinutes)
        newConfig.cycles = Int16(cycles)
        newConfig.createdAt = Date()
        
        try? viewContext.save()
        dismiss()
    }
}
