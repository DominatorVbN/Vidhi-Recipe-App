//
//  RecipeListViewModel.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation
import Observation

@Observable
final class RecipeListViewModel {
    // MARK: - State
    private(set) var recipes: [Recipe] = []
    private(set) var isLoading = false
    private(set) var error: Error?
    
    // MARK: - Dependencies
    private let recipeService: RecipeServiceProtocol
    
    // MARK: - Actions
    enum Action {
        case loadRecipes
        case refresh
        case selectRecipe(Recipe)
    }
    
    init(recipeService: RecipeServiceProtocol) {
        self.recipeService = recipeService
    }
    
    @MainActor
    func send(_ action: Action) {
        switch action {
        case .loadRecipes:
            loadRecipes()
        case .refresh:
            loadRecipes()
        case .selectRecipe:
            // Navigation handled by View via NavigationStack
            break
        }
    }
    
    @MainActor
    private func loadRecipes() {
        guard !isLoading else { return }
        
        isLoading = true
        error = nil
        
        Task {
            do {
                recipes = try await recipeService.fetchRecipes()
            } catch {
                self.error = error
            }
            isLoading = false
        }
    }
}
