//
//  Ingredient.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

struct Ingredient: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let name: String
    let quantity: Double
    let unit: String
    let notes: String?
    
    var displayText: String {
        let quantityText = quantity.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", quantity)
            : String(format: "%.1f", quantity)
        
        var text = "\(quantityText) \(unit) \(name)"
        if let notes {
            text += ", \(notes)"
        }
        return text
    }
}
