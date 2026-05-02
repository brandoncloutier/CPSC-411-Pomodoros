//
//  ContentView.swift
//  Pomodoros
//
//  Created by Brandon Cloutier on 4/20/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    // Pulls the Core Data stack viewContext from the environmen
    @Environment(\.managedObjectContext) private var viewContext
    
    // Executes a fetch request to fetch all managed Objects from the Core Data Stack
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \PomodoroConfiguration.createdAt, ascending: false)]
    )
    private var savedConfigurations: FetchedResults<PomodoroConfiguration>

    // State variables
    @State private var configToEdit: PomodoroConfiguration?
    @State private var selectedConfig: PomodoroConfiguration?
    
    var body: some View {
        NavigationStack {
            VStack {
                Text("Pomodoros")
                    .font(.largeTitle)
                    .padding()
                
                if savedConfigurations.isEmpty {
                    VStack(spacing: 8) {
                        Text("No configurations yet")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Tap Create to add your first Pomodoro configuration.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                } else {
                    List {
                        ForEach(savedConfigurations) { config in
                            VStack(alignment: .leading) {
                                Text(config.name ?? "Untitled")
                                    .font(.headline)
                                Text("\(config.studyMinutes) min study / \(config.breakMinutes) min break")
                                    .font(.caption)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedConfig = (selectedConfig == config) ? nil : config
                            }
                            .listRowBackground(selectedConfig == config ? Color.blue.opacity(0.2) : Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) {
                                    delete(config)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    configToEdit = config
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                        }
                    }
                    .sheet(item: $configToEdit) { config in
                        NavigationStack {
                            CreatePomodoroView(configuration: config)
                        }
                    }
                }
                
                if let selectedConfig {
                    NavigationLink(destination: TimerView(configuration: selectedConfig)) {
                        Text("Start")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal)
                } else {
                    Text("Start")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        .padding(.horizontal)
                }
                
                NavigationLink(destination: CreatePomodoroView()) {
                    Text("Create")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
    }
    
    // Deleting a specific config from the Pomodoro Configuration
    private func delete(_ config: PomodoroConfiguration) {
        viewContext.delete(config)
        try? viewContext.save()
    }
}
