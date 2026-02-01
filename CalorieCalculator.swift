import Foundation
import Combine

class CalorieCalculator: ObservableObject {
    @Published var calorieData: CalorieData

    private let caloriesPerBeer = 150.0
    private let userDefaults = UserDefaults.standard
    private let calorieDataKey = "calorieData"

    init() {
        // Load saved data or create new
        if let data = userDefaults.data(forKey: calorieDataKey),
           let decoded = try? JSONDecoder().decode(CalorieData.self, from: data) {
            self.calorieData = decoded
        } else {
            self.calorieData = CalorieData(
                weekStartDate: Date(),
                totalCaloriesBurned: 0,
                beerCount: 0,
                beersConsumed: 0
            )
        }

        // Check if we need to reset for new week
        if calorieData.shouldReset() {
            resetWeek()
        }
    }

    func updateCalories(_ newCalories: Double) {
        calorieData.totalCaloriesBurned = newCalories
        calorieData.beerCount = Int(newCalories / caloriesPerBeer)
        save()
    }

    func consumeBeer() {
        if calorieData.beersConsumed < calorieData.beerCount {
            calorieData.beersConsumed += 1
            save()
        }
    }

    func unconsumeBeer() {
        if calorieData.beersConsumed > 0 {
            calorieData.beersConsumed -= 1
            save()
        }
    }

    func resetWeek() {
        calorieData = CalorieData(
            weekStartDate: Date(),
            totalCaloriesBurned: 0,
            beerCount: 0,
            beersConsumed: 0
        )
        save()
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(calorieData) {
            userDefaults.set(encoded, forKey: calorieDataKey)
        }
    }
}//
//  CalorieCalculator.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

