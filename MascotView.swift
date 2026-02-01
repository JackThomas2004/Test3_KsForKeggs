import SwiftUI

struct MascotView: View {
    let mood: MascotMood
    @State private var isAnimating = false

    var body: some View {
        VStack {
            ZStack {
                // Beer body (golden/amber capsule)
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.yellow, .orange],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 120, height: 180)

                // Face
                VStack(spacing: 20) {
                    // Eyes
                    HStack(spacing: 30) {
                        Circle()
                            .fill(.black)
                            .frame(width: 15, height: 15)
                        Circle()
                            .fill(.black)
                            .frame(width: 15, height: 15)
                    }

                    // Mouth based on mood
                    mouthShape
                        .stroke(.black, lineWidth: 3)
                        .frame(width: 40, height: 20)
                }
                .offset(y: 10)
            }
            .scaleEffect(isAnimating ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isAnimating)
            .onAppear {
                isAnimating = true
            }
        }
    }

    
    private var mouthShape: Path {
        switch mood {
        case .sad:
            // Frown
            Path { path in
                path.move(to: CGPoint(x: 0, y: 20))
                path.addQuadCurve(
                    to: CGPoint(x: 40, y: 20),
                    control: CGPoint(x: 20, y: 10)
                )
            }
        case .neutral:
            // Slight smile
            Path { path in
                path.move(to: CGPoint(x: 0, y: 10))
                path.addQuadCurve(
                    to: CGPoint(x: 40, y: 10),
                    control: CGPoint(x: 20, y: 15)
                )
            }
        case .happy:
            // Big smile
            Path { path in
                path.move(to: CGPoint(x: 0, y: 5))
                path.addQuadCurve(
                    to: CGPoint(x: 40, y: 5),
                    control: CGPoint(x: 20, y: 20)
                )
            }
        }
    }
}//
//  MascotView.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

