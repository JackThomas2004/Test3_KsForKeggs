import Foundation

enum MascotMood {
    case sad      // 0-3 beers
    case neutral  // 4-7 beers
    case happy    // 8+ beers

    static func from(beerCount: Int) -> MascotMood {
        switch beerCount {
        case 0...3: return .sad
        case 4...7: return .neutral
        default: return .happy
        }
    }
}//
//  MascotMood.swift
//  KsForKegs
//
//  Created by Jack Thomas on 2026/01/31.
//

