//
//  Recipe.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

struct Recipe: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let title: String
    let description: String
    let imageName: String
    let servings: Int
    let prepTimeMinutes: Int
    let cookTimeMinutes: Int
    let dietary: DietaryInfo
    let ingredients: [Ingredient]
    let instructions: [Instruction]
    let tags: [String]
    let createdAt: Date
    let updatedAt: Date
    
    var totalTimeMinutes: Int {
        prepTimeMinutes + cookTimeMinutes
    }
}

struct DietaryInfo: Codable, Hashable, Sendable {
    let isVegetarian: Bool
    let isVegan: Bool
    let isGlutenFree: Bool
    let isDairyFree: Bool
}

struct Instruction: Identifiable, Codable, Hashable, Sendable {
    let stepNumber: Int
    let description: String
    let durationMinutes: Int?
    
    var id: Int { stepNumber }
}
