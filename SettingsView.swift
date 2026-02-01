import SwiftUI

struct SettingsView: View {
    @ObservedObject var whoopService: WhoopService

    var body: some View {
        Form {
            Section(header: Text("Whoop Connection")) {
                if whoopService.isAuthenticated {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Connected to Whoop")
                    }

                    Button("Disconnect", role: .destructive) {
                        whoopService.disconnect()
                    }
                } else {
                    Button("Connect Whoop") {
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let window = windowScene.windows.first {
                            whoopService.authenticate(presentationAnchor: window)
                        }
                    }

                    Text("Sign in with your Whoop account to sync your weekly activity data.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Section(header: Text("About")) {
                HStack {
                    Text("Conversion Rate")
                    Spacer()
                    Text("150 cal = 1 beer")
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("Week Reset")
                    Spacer()
                    Text("Every Monday")
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Settings")
    }
}//
//  SettingsView.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

