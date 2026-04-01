//
//  StreakManager.swift
//  Layman
//
//  Created by Harshit Kumar on 01/04/26.
//

import Foundation
import Combine

/// Manages daily reading streaks using UserDefaults.
class StreakManager: ObservableObject {


    static let shared = StreakManager()

    @Published var currentStreak: Int {
        didSet { UserDefaults.standard.set(currentStreak, forKey: "readingStreak") }
    }
    @Published var totalArticlesRead: Int {
        didSet { UserDefaults.standard.set(totalArticlesRead, forKey: "totalArticlesRead") }
    }

    private var lastReadDate: Date? {
        get { UserDefaults.standard.object(forKey: "lastReadDate") as? Date }
        set { UserDefaults.standard.set(newValue, forKey: "lastReadDate") }
    }

    private init() {
        self.currentStreak = UserDefaults.standard.integer(forKey: "readingStreak")
        self.totalArticlesRead = UserDefaults.standard.integer(forKey: "totalArticlesRead")
        checkStreakContinuity()
    }

    /// Call when user reads an article
    func recordArticleRead() {
        totalArticlesRead += 1

        let today = Calendar.current.startOfDay(for: Date())

        guard let lastDate = lastReadDate else {
            // First time reading
            currentStreak = 1
            lastReadDate = today
            return
        }

        let lastDay = Calendar.current.startOfDay(for: lastDate)

        if lastDay == today {
            // Already read today, no change
            return
        }

        let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

        if daysBetween == 1 {
            // Consecutive day — extend streak
            currentStreak += 1
        } else if daysBetween > 1 {
            // Missed days — reset streak
            currentStreak = 1
        }

        lastReadDate = today
    }

    /// Check if streak should be reset (called on app launch)
    private func checkStreakContinuity() {
        guard let lastDate = lastReadDate else { return }

        let today = Calendar.current.startOfDay(for: Date())
        let lastDay = Calendar.current.startOfDay(for: lastDate)
        let daysBetween = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

        if daysBetween > 1 {
            // Streak broken
            currentStreak = 0
        }
    }

    /// Streak emoji based on count
    var streakEmoji: String {
        switch currentStreak {
        case 0: return "📖"
        case 1...3: return "🔥"
        case 4...7: return "🔥🔥"
        case 8...14: return "🔥🔥🔥"
        default: return "⚡️"
        }
    }
}
