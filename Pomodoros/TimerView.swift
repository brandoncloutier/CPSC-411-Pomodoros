//
//  TimerView.swift
//  Pomodoros
//
//  Created by Alfred Hernandez on 4/10/26.
//

import SwiftUI

struct TimerView: View {
    // Defining a state object that view subscribes to and automatically rerenders on data change
    @StateObject private var timerManager: TimerManager
    @Environment(\.scenePhase) var scenePhase

    private let configurationName: String?

    // Taking in the Pomodoro Configuration and creates the Time Manager
    init(configuration: PomodoroConfiguration? = nil) {
        _timerManager = StateObject(wrappedValue: TimerManager(configuration: configuration))
        configurationName = configuration?.name
    }

    // Defining the view body
    var body: some View {
        VStack(spacing: 40) {
            Text(configurationName ?? "Study Session")
                .font(.headline)
                .foregroundColor(.secondary)
            
            Picker("Mode", selection: $timerManager.currentMode) {
                Text("Study").tag(TimerMode.study)
                Text("Break").tag(TimerMode.breakTime)
            }
            .pickerStyle(.segmented)
            .padding()
            .disabled(timerManager.isActive)

            // Circular Timer Display
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                
                Circle()
                    .trim(from: 0, to: CGFloat(timerManager.timeRemaining / timerManager.currentDuration))
                    .stroke(Color.blue, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeInOut, value: timerManager.timeRemaining)

                Text(formatTime(timerManager.timeRemaining))
                    .font(.system(size: 60, weight: .bold, design: .monospaced))
            }
            .padding(40)

            // Timer Controls
            HStack(spacing: 30) {
                Button(action: {
                    timerManager.isActive ? timerManager.pause() : timerManager.start()
                }) {
                    Image(systemName: timerManager.isActive ? "pause.fill" : "play.fill")
                        .font(.largeTitle)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .clipShape(Circle())
                }

                Button(action: timerManager.reset) {
                    Image(systemName: "arrow.clockwise")
                        .font(.title)
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .clipShape(Circle())
                }
            }
        }
        .navigationTitle("Pomodoro")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: scenePhase) { oldPhase, newPhase in
            if newPhase == .background {
                timerManager.appMovedToBackground()
            } else if newPhase == .active {
                timerManager.appReturnedToForeground()
            }
        }
    }

    // Format function to take in secons and render minutes + seconds
    func formatTime(_ seconds: TimeInterval) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}

#Preview {
    NavigationStack {
        TimerView()
    }
}
