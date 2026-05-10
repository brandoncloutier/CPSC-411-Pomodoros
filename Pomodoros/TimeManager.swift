//
//  TimeManager.swift
//  StudyTimer
//
//  Created by Alfred Hernandez on 4/12/26.
//

import Foundation
import SwiftUI
import Combine

// Create an enum to manage our two states
enum TimerMode {
    case study
    case breakTime
}

class TimerManager: ObservableObject {
    // Variables that view elements can subscribe to
    @Published var timeRemaining: TimeInterval
    @Published var isActive = false
    @Published var currentMode: TimerMode = .study {
        didSet {
            guard oldValue != currentMode else { return }
            switchMode(from: oldValue)
        }
    }

    let studyDuration: TimeInterval
    let breakDuration: TimeInterval

    private var studyTimeRemaining: TimeInterval
    private var breakTimeRemaining: TimeInterval

    var currentDuration: TimeInterval {
        switch currentMode {
        case .study: return studyDuration
        case .breakTime: return breakDuration
        }
    }

    private var timer: Timer?
    private var backgroundDate: Date?

    // Initializer function for observable objects
    init(studyMinutes: Int = 25, breakMinutes: Int = 5) {
        let study = TimeInterval(studyMinutes * 60)
        let breakTime = TimeInterval(breakMinutes * 60)
        self.studyDuration = study
        self.breakDuration = breakTime
        self.studyTimeRemaining = study
        self.breakTimeRemaining = breakTime
        self.timeRemaining = study
    }

    convenience init(configuration: PomodoroConfiguration?) {
        if let configuration {
            self.init(
                studyMinutes: Int(configuration.studyMinutes),
                breakMinutes: Int(configuration.breakMinutes)
            )
        } else {
            self.init()
        }
    }

    // Start function to start the timer logic
    func start() {
        isActive = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.handleTimerCompletion()
            }
        }
    }

    // Pause the timer
    func pause() {
        isActive = false
        timer?.invalidate()
    }

    // Reset the timer
    func reset() {
        pause()
        timeRemaining = currentDuration
        switch currentMode {
        case .study: studyTimeRemaining = studyDuration
        case .breakTime: breakTimeRemaining = breakDuration
        }
    }

    // Swith the timer mode from study to break
    private func switchMode(from previous: TimerMode) {
        pause()
        switch previous {
        case .study: studyTimeRemaining = timeRemaining
        case .breakTime: breakTimeRemaining = timeRemaining
        }
        switch currentMode {
        case .study: timeRemaining = studyTimeRemaining
        case .breakTime: timeRemaining = breakTimeRemaining
        }
    }
    
    private func handleTimerCompletion() {
        pause()
        // Add logic here to automatically change modes
        // can also add haptic notifications
    }
    
    // Background/Foreground logic
    func appMovedToBackground() { if isActive { backgroundDate = Date() } }
    func appReturnedToForeground() {
        guard let backgroundDate = backgroundDate, isActive else { return }
        let timePassed = Date().timeIntervalSince(backgroundDate)
        timeRemaining = max(0, timeRemaining - timePassed)
    }
}
