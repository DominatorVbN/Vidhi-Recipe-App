//
//  RecipeDetailViewModelTests.swift
//  VidhiTests
//
//  Created by Amit on 16/3/26.
//

import Testing
import Foundation
@testable import Vidhi

@Suite("RecipeDetailViewModel Tests")
struct RecipeDetailViewModelTests {
    
    func createTestRecipe(servings: Int = 4) -> Recipe {
        Recipe(
            id: UUID(),
            title: "Test Recipe",
            description: "Test",
            imageName: "fork.knife",
            servings: servings,
            prepTimeMinutes: 10,
            cookTimeMinutes: 20,
            dietary: DietaryInfo(isVegetarian: true, isVegan: false, isGlutenFree: false, isDairyFree: false),
            ingredients: [
                Ingredient(id: UUID(), name: "Flour", quantity: 2, unit: "cups", notes: nil),
                Ingredient(id: UUID(), name: "Sugar", quantity: 1, unit: "cup", notes: nil)
            ],
            instructions: [],
            tags: [],
            createdAt: Date(),
            updatedAt: Date()
        )
    }
    
    @Test("Initial state matches recipe servings")
    func testInitialState() {
        // Given
        let recipe = createTestRecipe(servings: 4)
        
        // When
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        
        // Then
        #expect(viewModel.currentServings == 4)
        #expect(viewModel.scaleFactor == 1.0)
    }
    
    @Test("Increment servings increases count")
    func testIncrementServings() {
        // Given
        let recipe = createTestRecipe(servings: 4)
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        
        // When
        viewModel.send(.incrementServings)
        
        // Then
        #expect(viewModel.currentServings == 5)
        #expect(viewModel.scaleFactor == 1.25)
    }
    
    @Test("Decrement servings decreases count")
    func testDecrementServings() {
        // Given
        let recipe = createTestRecipe(servings: 4)
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        
        // When
        viewModel.send(.decrementServings)
        
        // Then
        #expect(viewModel.currentServings == 3)
        #expect(viewModel.scaleFactor == 0.75)
    }
    
    @Test("Cannot decrement below 1 serving")
    func testDecrementMinimum() {
        // Given
        let recipe = createTestRecipe(servings: 1)
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        
        // When
        viewModel.send(.decrementServings)
        
        // Then
        #expect(viewModel.currentServings == 1)
        #expect(viewModel.scaleFactor == 1.0)
    }
    
    @Test("Cannot increment above 24 servings")
    func testIncrementMaximum() {
        // Given
        let recipe = createTestRecipe(servings: 24)
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        
        // When
        viewModel.send(.incrementServings)
        
        // Then
        #expect(viewModel.currentServings == 24)
        #expect(viewModel.scaleFactor == 1.0)
    }
    
    @Test("Reset servings returns to original")
    func testResetServings() {
        // Given
        let recipe = createTestRecipe(servings: 4)
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        viewModel.send(.incrementServings)
        viewModel.send(.incrementServings)
        
        // When
        viewModel.send(.resetServings)
        
        // Then
        #expect(viewModel.currentServings == 4)
        #expect(viewModel.scaleFactor == 1.0)
    }
    
    @Test("Scaled quantity calculates correctly")
    func testScaledQuantity() {
        // Given
        let recipe = createTestRecipe(servings: 4)
        let viewModel = RecipeDetailViewModel(recipe: recipe)
        let ingredient = Ingredient(id: UUID(), name: "Flour", quantity: 2, unit: "cups", notes: nil)
        
        // When - double the servings
        viewModel.send(.incrementServings)
        viewModel.send(.incrementServings)
        viewModel.send(.incrementServings)
        viewModel.send(.incrementServings)
        
        // Then - servings should be 8, scale factor 2.0
        #expect(viewModel.currentServings == 8)
        let scaled = viewModel.scaledQuantity(for: ingredient)
        #expect(scaled == "4") // 2 cups * 2 = 4 cups
    }
}
