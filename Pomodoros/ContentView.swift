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
            ZStack {
                // Background color
                LinearGradient(
                    colors: [
                        Color(red: 0.16, green: 0.32, blue: 0.75),
                        Color(red: 0.30, green: 0.55, blue: 0.92)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                // Rendering the body components
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        Image(systemName: "timer")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        Text("Pomodoros")
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 20)

                    // If there are no configurations in the database -> render the place holder text
                    if savedConfigurations.isEmpty {
                        VStack(spacing: 16) {
                            Image(systemName: "tray")
                                .font(.system(size: 56, weight: .light))
                                .foregroundColor(.white.opacity(0.85))
                            Text("No configurations yet")
                                .font(.headline)
                                .foregroundColor(.white)
                            Text("Tap Create to add your first Pomodoro configuration.")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.85))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .padding()
                    } else {
                        // Iterating through list of configurations and rendering a component for each
                        List {
                            ForEach(savedConfigurations) { config in
                                HStack(spacing: 14) {
                                    ZStack {
                                        Circle()
                                            .fill(Color.white.opacity(0.25))
                                            .frame(width: 44, height: 44)
                                        Image(systemName: "clock.fill")
                                            .font(.system(size: 20, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(config.name ?? "Untitled")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        HStack(spacing: 8) {
                                            Label("Timer: \(config.studyMinutes)m", systemImage: "timer")
                                                .font(.caption.weight(.semibold))
                                                .foregroundColor(.white.opacity(0.95))
                                            Text("•")
                                                .foregroundColor(.white.opacity(0.6))
                                            Label("Break: \(config.breakMinutes)m", systemImage: "pause.circle.fill")
                                                .font(.caption.weight(.semibold))
                                                .foregroundColor(.white.opacity(0.95))
                                        }
                                    }
                                    Spacer()
                                }
                                .padding(.vertical, 14)
                                .padding(.horizontal, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color.white.opacity(selectedConfig == config ? 0.32 : 0.18))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(Color.white.opacity(selectedConfig == config ? 0.9 : 0.0), lineWidth: 2)
                                )
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedConfig = (selectedConfig == config) ? nil : config
                                }
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .listRowInsets(EdgeInsets(top: 6, leading: 20, bottom: 6, trailing: 20))

                                // Option buttons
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
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .background(Color.clear)
                        .sheet(item: $configToEdit) { config in
                            NavigationStack {
                                CreatePomodoroView(configuration: config)
                            }
                        }
                    }

                    // =========================================================================
                    // Vertical Stack showing start and create button
                    // =========================================================================
                    VStack(spacing: 12) {
                        // Render start button based on selected configuration
                        if let selectedConfig {
                            NavigationLink(destination: TimerView(configuration: selectedConfig)) {
                                HStack(spacing: 8) {
                                    Image(systemName: "play.fill")
                                    Text("Start")
                                        .font(.headline)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white)
                                )
                                .foregroundColor(Color(red: 0.16, green: 0.32, blue: 0.75))
                                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
                            }
                        } else {
                            HStack(spacing: 8) {
                                Image(systemName: "play.fill")
                                Text("Start")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.white.opacity(0.35))
                            )
                            .foregroundColor(.white.opacity(0.7))
                        }

                        // Create button
                        NavigationLink(destination: CreatePomodoroView()) {
                            HStack(spacing: 8) {
                                Image(systemName: "plus.circle.fill")
                                Text("Create")
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(Color.white, lineWidth: 2)
                            )
                            .foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // Deleting a specific config from the Pomodoro Configuration
    private func delete(_ config: PomodoroConfiguration) {
        viewContext.delete(config)
        try? viewContext.save()
    }
}
