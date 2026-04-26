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

    let configuration: PomodoroConfiguration?

    @State private var name: String
    @State private var studyMinutes: Int
    @State private var breakMinutes: Int

    init(configuration: PomodoroConfiguration? = nil) {
        self.configuration = configuration
        _name = State(initialValue: configuration?.name ?? "")
        _studyMinutes = State(initialValue: Int(configuration?.studyMinutes ?? 25))
        _breakMinutes = State(initialValue: Int(configuration?.breakMinutes ?? 5))
    }

    private var isEditing: Bool { configuration != nil }

    var body: some View {
        Form {
            TextField("Name", text: $name)

            Stepper("Study: \(studyMinutes) min", value: $studyMinutes, in: 1...120)
            Stepper("Break: \(breakMinutes) min", value: $breakMinutes, in: 1...60)

            Button(isEditing ? "Save" : "Add") {
                saveConfiguration()
            }
            .disabled(name.isEmpty)
        }
        .navigationTitle(isEditing ? "Edit Pomodoro" : "Create Pomodoro")
    }

    private func saveConfiguration() {
        let config = configuration ?? PomodoroConfiguration(context: viewContext)
        config.name = name
        config.studyMinutes = Int16(studyMinutes)
        config.breakMinutes = Int16(breakMinutes)
        if !isEditing {
            config.createdAt = Date()
        }

        try? viewContext.save()
        dismiss()
    }
}
