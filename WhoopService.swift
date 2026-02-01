import Foundation
import AuthenticationServices
import Combine

class WhoopService: NSObject, ObservableObject {
    @Published var isAuthenticated = false
    @Published var accessToken: String?

    // Replace with your Whoop Developer credentials
    private let clientId = "f72a96b6-5697-44a2-8090-c69332ec2c2f"
    private let clientSecret = "344cd79cb4dbbd869af436e83b9709df3314304c677a2c8fba90de3c64d90335"
    private let redirectUri = "ksforkeg://auth/callback"
    private let baseURL = "https://api.whoop.com"

    private let userDefaults = UserDefaults.standard
    private let tokenKey = "whoopAccessToken"

    override init() {
        super.init()
        loadSavedToken()
    }

    private func loadSavedToken() {
        if let token = userDefaults.string(forKey: tokenKey) {
            accessToken = token
            isAuthenticated = true
        }
    }

    // MARK: - OAuth Flow
    func authenticate(presentationAnchor: ASPresentationAnchor) {
        let authURL = URL(string: "\(baseURL)/oauth/oauth2/auth?client_id=\(clientId)&redirect_uri=\(redirectUri)&response_type=code&scope=read:recovery read:cycles read:workout")!

        let session = ASWebAuthenticationSession(
            url: authURL,
            callbackURLScheme: "ksforkeg"
        ) { [weak self] callbackURL, error in
            guard let self = self,
                  let callbackURL = callbackURL,
                  let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?
                    .queryItems?.first(where: { $0.name == "code" })?.value else {
                return
            }

            self.exchangeCodeForToken(code: code)
        }

        session.presentationContextProvider = self
        session.start()
    }

    private func exchangeCodeForToken(code: String) {
        let tokenURL = URL(string: "\(baseURL)/oauth/oauth2/token")!
        var request = URLRequest(url: tokenURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: String] = [
            "grant_type": "authorization_code",
            "code": code,
            "client_id": clientId,
            "client_secret": clientSecret,
            "redirect_uri": redirectUri
        ]

        request.httpBody = try? JSONSerialization.data(withJSONObject: body)

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let self = self,
                  let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let token = json["access_token"] as? String else {
                return
            }

            DispatchQueue.main.async {
                self.accessToken = token
                self.isAuthenticated = true
                self.userDefaults.set(token, forKey: self.tokenKey)
            }
        }.resume()
    }

    func disconnect() {
        accessToken = nil
        isAuthenticated = false
        userDefaults.removeObject(forKey: tokenKey)
    }

    // MARK: - Fetch Calorie Data
    func fetchWeeklyCalories(completion: @escaping (Double?) -> Void) {
        guard let token = accessToken else {
            completion(nil)
            return
        }

        // Get Monday of current week
        let calendar = Calendar.current
        let today = Date()
        let weekday = calendar.component(.weekday, from: today)
        let daysToSubtract = weekday == 1 ? 6 : weekday - 2  // Sunday = 1, Monday = 2
        guard let monday = calendar.date(byAdding: .day, value: -daysToSubtract, to: today) else {
            completion(nil)
            return
        }
        let mondayStart = calendar.startOfDay(for: monday)

        let dateFormatter = ISO8601DateFormatter()
        let startDate = dateFormatter.string(from: mondayStart)
        let endDate = dateFormatter.string(from: today)

        let urlString = "\(baseURL)/v1/activity/workout?start=\(startDate)&end=\(endDate)"
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let workouts = json["records"] as? [[String: Any]] else {
                DispatchQueue.main.async {
                    completion(nil)
                }
                return
            }

            var totalCalories: Double = 0
            for workout in workouts {
                if let score = workout["score"] as? [String: Any],
                   let kilojoules = score["kilojoule"] as? Double {
                    totalCalories += kilojoules * 0.239006  // Convert kJ to kcal
                }
            }

            DispatchQueue.main.async {
                completion(totalCalories)
            }

            // Check for token expiration
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 401 {
                DispatchQueue.main.async {
                    self?.disconnect()
                }
            }
        }.resume()
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding
extension WhoopService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return ASPresentationAnchor()
    }
}//
//  WhoopService.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

