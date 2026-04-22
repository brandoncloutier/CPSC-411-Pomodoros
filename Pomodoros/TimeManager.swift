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
    
    var duration: TimeInterval {
        switch self {
        case .study: return 1500 // 25 minutes
        case .breakTime: return 300 // 5 minutes
        }
    }
}

class TimerManager: ObservableObject {
    @Published var timeRemaining: TimeInterval = 1500
    @Published var isActive = false
    @Published var currentMode: TimerMode = .study {
        didSet {
            // Automatically reset the timer when modes are switched
            reset()
        }
    }
    
    private var timer: Timer?
    private var backgroundDate: Date?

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

    func pause() {
        isActive = false
        timer?.invalidate()
    }
    
    func reset() {
        pause()
        timeRemaining = currentMode.duration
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
