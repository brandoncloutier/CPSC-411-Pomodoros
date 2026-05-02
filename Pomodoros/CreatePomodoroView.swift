//
//  CreatePomodoroView.swift
//  Pomodoros
//
//  Created by Brandon Cloutier on 4/20/26.
//

import SwiftUI
import CoreData

struct CreatePomodoroView: View {
    // Importing the context into the view
    @Environment(\.managedObjectContext) private var viewContext
    // Importing the dismiss functionality for the nav bar
    @Environment(\.dismiss) private var dismiss

    let configuration: PomodoroConfiguration?

    // Defining state variables
    @State private var name: String
    @State private var studyMinutes: Int
    @State private var breakMinutes: Int

    // Initializer function that sets the configuration based on if one was passed
    // -> initializing the values of the state variables
    init(configuration: PomodoroConfiguration? = nil) {
        self.configuration = configuration
        _name = State(initialValue: configuration?.name ?? "")
        _studyMinutes = State(initialValue: Int(configuration?.studyMinutes ?? 25))
        _breakMinutes = State(initialValue: Int(configuration?.breakMinutes ?? 5))
    }

    // Check if this form is editing a configuration or is a new configuration
    private var isEditing: Bool { configuration != nil }

    // Defining the View
    var body: some View {
        // Form, all the fields automatically update when the variables update
        Form {
            TextField("Name", text: $name)

            Stepper("Study: \(studyMinutes) min", value: $studyMinutes, in: 1...120)
            Stepper("Break: \(breakMinutes) min", value: $breakMinutes, in: 1...60)

            // When the button is clicked it executes the saveConfiguration function
            Button(isEditing ? "Save" : "Add") {
                saveConfiguration()
            }
            .disabled(name.isEmpty)
        }
        .navigationTitle(isEditing ? "Edit Pomodoro" : "Create Pomodoro")
    }

    private func saveConfiguration() {
        // Set the config to the configuration passed in the init or create a new PomodoroConfiguration managed object in the core data stack passing in the viewContext
        let config = configuration ?? PomodoroConfiguration(context: viewContext)

        // Set the config values
        config.name = name
        config.studyMinutes = Int16(studyMinutes)
        config.breakMinutes = Int16(breakMinutes)
        if !isEditing {
            config.createdAt = Date()
        }

        // Save the config
        try? viewContext.save()

        // Dismiss the view
        dismiss()
    }
}
