//
//  RecipeListViewModelTests.swift
//  VidhiTests
//
//  Created by Amit on 16/3/26.
//

import Testing
import Foundation
@testable import Vidhi

// Mock RecipeService for testing
final class MockRecipeService: RecipeServiceProtocol {
    var shouldFail = false
    var mockRecipes: [Recipe] = []
    var fetchRecipesCalled = false
    
    func fetchRecipes() async throws -> [Recipe] {
        fetchRecipesCalled = true
        
        if shouldFail {
            throw ServiceError.networkError(NSError(domain: "test", code: -1))
        }
        
        return mockRecipes
    }
    
    func fetchRecipe(id: UUID) async throws -> Recipe {
        mockRecipes.first ?? createMockRecipe()
    }
    
    func searchRecipes(query: String, filter: SearchFilter) async throws -> [Recipe] {
        mockRecipes
    }
    
    private func createMockRecipe() -> Recipe {
        Recipe(
            id: UUID(),
            title: "Test Recipe",
            description: "Test",
            imageName: "fork.knife",
            servings: 4,
            prepTimeMinutes: 10,
            cookTimeMinutes: 20,
            dietary: DietaryInfo(isVegetarian: true, isVegan: false, isGlutenFree: false, isDairyFree: false),
            ingredients: [],
            instructions: [],
            tags: [],
            createdAt: Date(),
            updatedAt: Date()
        )
    }
}

@Suite("RecipeListViewModel Tests")
struct RecipeListViewModelTests {
    
    @Test("Load recipes successfully")
    @MainActor
    func testLoadRecipesSuccess() async {
        // Given
        let mockService = MockRecipeService()
        mockService.mockRecipes = [
            Recipe(
                id: UUID(),
                title: "Recipe 1",
                description: "Test",
                imageName: "fork.knife",
                servings: 2,
                prepTimeMinutes: 10,
                cookTimeMinutes: 15,
                dietary: DietaryInfo(isVegetarian: true, isVegan: false, isGlutenFree: false, isDairyFree: false),
                ingredients: [],
                instructions: [],
                tags: [],
                createdAt: Date(),
                updatedAt: Date()
            )
        ]
        let viewModel = RecipeListViewModel(recipeService: mockService)
        
        // When
        viewModel.send(.loadRecipes)
        
        // Give async task time to complete
        try? await Task.sleep(for: .milliseconds(100))
        
        // Then
        #expect(mockService.fetchRecipesCalled == true)
        #expect(viewModel.recipes.count == 1)
        #expect(viewModel.recipes.first?.title == "Recipe 1")
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
    }
    
    @Test("Load recipes handles error")
    @MainActor
    func testLoadRecipesError() async {
        // Given
        let mockService = MockRecipeService()
        mockService.shouldFail = true
        let viewModel = RecipeListViewModel(recipeService: mockService)
        
        // When
        viewModel.send(.loadRecipes)
        
        // Give async task time to complete
        try? await Task.sleep(for: .milliseconds(100))
        
        // Then
        #expect(viewModel.recipes.isEmpty)
        #expect(viewModel.error != nil)
        #expect(viewModel.isLoading == false)
    }
    
    @Test("Refresh action reloads recipes")
    @MainActor
    func testRefreshAction() async {
        // Given
        let mockService = MockRecipeService()
        mockService.mockRecipes = [
            Recipe(
                id: UUID(),
                title: "Refreshed Recipe",
                description: "Test",
                imageName: "fork.knife",
                servings: 4,
                prepTimeMinutes: 10,
                cookTimeMinutes: 20,
                dietary: DietaryInfo(isVegetarian: true, isVegan: false, isGlutenFree: false, isDairyFree: false),
                ingredients: [],
                instructions: [],
                tags: [],
                createdAt: Date(),
                updatedAt: Date()
            )
        ]
        let viewModel = RecipeListViewModel(recipeService: mockService)
        
        // When
        viewModel.send(.refresh)
        
        // Give async task time to complete
        try? await Task.sleep(for: .milliseconds(100))
        
        // Then
        #expect(viewModel.recipes.count == 1)
        #expect(viewModel.recipes.first?.title == "Refreshed Recipe")
    }
}
