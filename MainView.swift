import SwiftUI

struct MainView: View {
    @StateObject private var calculator = CalorieCalculator()
    @StateObject private var whoopService = WhoopService()
    @State private var isRefreshing = false

    var body: some View {
        NavigationView {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.orange.opacity(0.3), Color.yellow.opacity(0.2)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 30) {
                                   // Mascot - now reflects remaining beers
                                   MascotView(mood: MascotMood.from(beerCount: calculator.calorieData.beersRemaining))
                                       .frame(height: 250)

                                   // Beers remaining - main focus
                                   VStack(spacing: 8) {
                                       Text("\(calculator.calorieData.beersRemaining)")
                                           .font(.system(size: 80, weight: .bold))
                                           .foregroundColor(.orange)

                                       Text(calculator.calorieData.beersRemaining == 1 ? "Beer Left" : "Beers Left")
                                           .font(.title)
                                           .foregroundColor(.secondary)

                                       Text(calculator.calorieData.isWeekend ? "for this weekend" : "remaining")
                                           .font(.subheadline)
                                           .foregroundColor(.secondary)
                                   }

                                   // Beer breakdown
                                   HStack(spacing: 20) {
                                       VStack {
                                           Text("\(calculator.calorieData.beerCount)")
                                               .font(.title2)
                                               .fontWeight(.bold)
                                           Text("Earned")
                                               .font(.caption)
                                               .foregroundColor(.secondary)
                                       }

                                       Text("−")
                                           .font(.title)
                                           .foregroundColor(.secondary)

                                       VStack {
                                           Text("\(calculator.calorieData.beersConsumed)")
                                               .font(.title2)
                                               .fontWeight(.bold)
                                               .foregroundColor(.red)
                                           Text("Consumed")
                                               .font(.caption)
                                               .foregroundColor(.secondary)
                                       }

                                       Text("=")
                                           .font(.title)
                                           .foregroundColor(.secondary)

                                       VStack {
                                           Text("\(calculator.calorieData.beersRemaining)")
                                               .font(.title2)
                                               .fontWeight(.bold)
                                               .foregroundColor(.green)
                                           Text("Left")
                                               .font(.caption)
                                               .foregroundColor(.secondary)
                                       }
                                   }
                                   .padding()
                                   .background(Color.white.opacity(0.7))
                                   .cornerRadius(12)

                                   // Beer consumption controls
                                   VStack(spacing: 12) {
                                       Text("Track Your Consumption")
                                           .font(.headline)
                                           .foregroundColor(.secondary)

                                       HStack(spacing: 20) {
                                           // Minus button
                                           Button(action: {
                                               calculator.unconsumeBeer()
                                           }) {
                                               Image(systemName: "minus.circle.fill")
                                                   .font(.system(size: 50))
                                                   .foregroundColor(calculator.calorieData.beersConsumed > 0 ? .orange : .gray)
                                           }
                                           .disabled(calculator.calorieData.beersConsumed == 0)

                                           // Current consumed count
                                           VStack {
                                               Text("🍺")
                                                   .font(.system(size: 40))
                                               Text("\(calculator.calorieData.beersConsumed)")
                                                   .font(.title)
                                                   .fontWeight(.bold)
                                           }

                                           // Plus button
                                           Button(action: {
                                               calculator.consumeBeer()
                                           }) {
                                               Image(systemName: "plus.circle.fill")
                                                   .font(.system(size: 50))
                                                   .foregroundColor(calculator.calorieData.beersConsumed < calculator.calorieData.beerCount ? .orange : .gray)
                                           }
                                           .disabled(calculator.calorieData.beersConsumed >= calculator.calorieData.beerCount)
                                       }
                                   }
                                   .padding()
                                   .background(Color.white.opacity(0.5))
                                   .cornerRadius(12)

                                   // Calories detail
                                   VStack(spacing: 4) {
                                       Text(String(format: "%.0f calories burned", calculator.calorieData.totalCaloriesBurned))
                                           .font(.headline)
                                           .foregroundColor(.secondary)

                                       Text("this week")
                                           .font(.caption)
                                           .foregroundColor(.secondary.opacity(0.7))
                                   }

                                   Spacer()

                    // Refresh button
                    Button(action: refreshData) {
                        HStack {
                            if isRefreshing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Image(systemName: "arrow.clockwise")
                            }
                            Text("Sync Whoop")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .cornerRadius(12)
                    }
                    .disabled(isRefreshing || !whoopService.isAuthenticated)
                    .padding(.horizontal)
                }
                .padding()
            }
            .navigationTitle("K's for Kegs")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView(whoopService: whoopService)) {
                        Image(systemName: "gear")
                    }
                }
            }
        }
        .onAppear {
            // Auto-sync if authenticated
            if whoopService.isAuthenticated {
                refreshData()
            }
        }
    }

    private func refreshData() {
        guard !isRefreshing else { return }
        isRefreshing = true

        whoopService.fetchWeeklyCalories { calories in
            if let calories = calories {
                calculator.updateCalories(calories)
            }
            isRefreshing = false
        }
    }
}//
//  MainView.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

