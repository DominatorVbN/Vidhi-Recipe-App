//
//  RecipeDetailViewModel.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation
import Observation

@Observable
final class RecipeDetailViewModel {
    // MARK: - State
    private(set) var recipe: Recipe
    var currentServings: Int
    
    // MARK: - Computed
    var scaleFactor: Double {
        Double(currentServings) / Double(recipe.servings)
    }
    
    // MARK: - Actions
    enum Action {
        case incrementServings
        case decrementServings
        case resetServings
    }
    
    init(recipe: Recipe) {
        self.recipe = recipe
        self.currentServings = recipe.servings
    }
    
    func send(_ action: Action) {
        switch action {
        case .incrementServings:
            currentServings = min(currentServings + 1, 24)
        case .decrementServings:
            currentServings = max(currentServings - 1, 1)
        case .resetServings:
            currentServings = recipe.servings
        }
    }
    
    func scaledQuantity(for ingredient: Ingredient) -> String {
        let scaled = ingredient.quantity * scaleFactor
        if scaled.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", scaled)
        } else {
            return String(format: "%.1f", scaled)
        }
    }
}
