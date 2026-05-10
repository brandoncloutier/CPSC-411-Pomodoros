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
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.32, blue: 0.75),
                    Color(red: 0.30, green: 0.55, blue: 0.92)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack(spacing: 12) {
                    Image(systemName: isEditing ? "pencil.circle.fill" : "plus.circle.fill")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    Text(isEditing ? "Edit Pomodoro" : "Create Pomodoro")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.top, 16)
                .padding(.bottom, 4)

                // Form to render inputs for name, timer length and break length
                Form {
                    Section {
                        HStack(spacing: 12) {
                            Image(systemName: "tag.fill")
                                .foregroundColor(.white.opacity(0.9))
                            TextField("Name", text: $name)
                                .foregroundColor(.white)
                                .tint(.white)
                        }
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.18))
                                .padding(.vertical, 4)
                        )
                        .listRowSeparator(.hidden)

                        HStack(spacing: 12) {
                            Image(systemName: "timer")
                                .foregroundColor(.white.opacity(0.9))
                            Stepper("Study: \(studyMinutes) min", value: $studyMinutes, in: 1...120)
                                .foregroundColor(.white)
                        }
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.18))
                                .padding(.vertical, 4)
                        )
                        .listRowSeparator(.hidden)

                        HStack(spacing: 12) {
                            Image(systemName: "pause.circle.fill")
                                .foregroundColor(.white.opacity(0.9))
                            Stepper("Break: \(breakMinutes) min", value: $breakMinutes, in: 1...60)
                                .foregroundColor(.white)
                        }
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color.white.opacity(0.18))
                                .padding(.vertical, 4)
                        )
                        .listRowSeparator(.hidden)
                    }

                    Section {
                        // When the button is clicked it executes the saveConfiguration function
                        Button(isEditing ? "Save" : "Add") {
                            saveConfiguration()
                        }
                        .disabled(name.isEmpty)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .font(.headline)
                        .foregroundColor(name.isEmpty ? .white.opacity(0.6) : Color(red: 0.16, green: 0.32, blue: 0.75))
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(name.isEmpty ? Color.white.opacity(0.35) : Color.white)
                        )
                        .listRowSeparator(.hidden)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .contentMargins(.top, 0, for: .scrollContent)
            }
        }
        .toolbarBackground(Color(red: 0.16, green: 0.32, blue: 0.75), for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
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
