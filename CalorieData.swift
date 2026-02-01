import Foundation

struct CalorieData: Codable {
    var weekStartDate: Date
    var totalCaloriesBurned: Double
    var beerCount: Int
    var beersConsumed: Int

    var beersRemaining: Int {
        return max(0, beerCount - beersConsumed)
    }

    var isWeekend: Bool {
        Calendar.current.isDateInWeekend(Date())
    }

    func shouldReset() -> Bool {
        // Reset on Monday if a week has passed
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        let daysSinceStart = calendar.dateComponents([.day], from: weekStartDate, to: Date()).day ?? 0
        return weekday == 2 && daysSinceStart >= 7
    }
}
//  CalorieData.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

