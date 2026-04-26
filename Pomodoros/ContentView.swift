//
//  ContentView.swift
//  Pomodoros
//
//  Created by Brandon Cloutier on 4/20/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \PomodoroConfiguration.createdAt, ascending: false)]
    )
    private var savedConfigurations: FetchedResults<PomodoroConfiguration>
    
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
                        }
                        .onDelete(perform: deleteConfigurations)
                    }
                }
                
                NavigationLink(destination: TimerView()) {
                    Text("Start")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                .padding(.horizontal)
                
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
    
    private func deleteConfigurations(offsets: IndexSet) {
        for index in offsets {
            viewContext.delete(savedConfigurations[index])
        }
        try? viewContext.save()
    }
}
