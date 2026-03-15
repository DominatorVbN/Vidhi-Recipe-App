//
//  RecipeDetailView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct RecipeDetailView: View {
    @State private var viewModel: RecipeDetailViewModel
    
    init(recipe: Recipe) {
        _viewModel = State(initialValue: RecipeDetailViewModel(recipe: recipe))
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Header with image and title
                VStack(spacing: 16) {
                    Image(systemName: viewModel.recipe.imageName)
                        .font(.system(size: 100))
                        .foregroundStyle(.tint)
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 20))
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text(viewModel.recipe.title)
                            .font(.title.bold())
                        
                        Text(viewModel.recipe.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                        
                        // Recipe metadata
                        HStack(spacing: 20) {
                            Label("\(viewModel.currentServings) servings", systemImage: "person.2")
                            Label("\(viewModel.recipe.prepTimeMinutes) min prep", systemImage: "clock")
                            Label("\(viewModel.recipe.cookTimeMinutes) min cook", systemImage: "flame")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        
                        // Dietary tags
                        HStack(spacing: 8) {
                            if viewModel.recipe.dietary.isVegetarian {
                                DietaryBadge(text: "Vegetarian", icon: "leaf.fill", color: .green)
                            }
                            if viewModel.recipe.dietary.isVegan {
                                DietaryBadge(text: "Vegan", icon: "leaf", color: .green)
                            }
                            if viewModel.recipe.dietary.isGlutenFree {
                                DietaryBadge(text: "Gluten-Free", icon: "g.circle", color: .orange)
                            }
                            if viewModel.recipe.dietary.isDairyFree {
                                DietaryBadge(text: "Dairy-Free", icon: "d.circle", color: .blue)
                            }
                        }
                    }
                }
                .padding(.horizontal)
                
                Divider()
                
                // Servings adjuster
                ServingsAdjusterView(
                    currentServings: viewModel.currentServings,
                    originalServings: viewModel.recipe.servings,
                    onIncrement: { viewModel.send(.incrementServings) },
                    onDecrement: { viewModel.send(.decrementServings) },
                    onReset: { viewModel.send(.resetServings) }
                )
                .padding(.horizontal)
                
                // Ingredients section
                IngredientsSection(
                    ingredients: viewModel.recipe.ingredients,
                    scaleFactor: viewModel.scaleFactor,
                    viewModel: viewModel
                )
                
                Divider()
                
                // Instructions section
                InstructionsSection(instructions: viewModel.recipe.instructions)
            }
            .padding(.vertical)
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DietaryBadge: View {
    let text: String
    let icon: String
    let color: Color
    
    var body: some View {
        Label(text, systemImage: icon)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15), in: Capsule())
            .foregroundStyle(color)
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: Recipe(
            id: UUID(),
            title: "Margherita Pizza",
            description: "Classic Italian pizza",
            imageName: "fork.knife",
            servings: 4,
            prepTimeMinutes: 20,
            cookTimeMinutes: 15,
            dietary: DietaryInfo(isVegetarian: true, isVegan: false, isGlutenFree: false, isDairyFree: false),
            ingredients: [
                Ingredient(id: UUID(), name: "Pizza dough", quantity: 1, unit: "ball", notes: nil),
                Ingredient(id: UUID(), name: "Tomato sauce", quantity: 0.5, unit: "cup", notes: nil)
            ],
            instructions: [
                Instruction(stepNumber: 1, description: "Preheat oven", durationMinutes: 10),
                Instruction(stepNumber: 2, description: "Roll out dough", durationMinutes: 5)
            ],
            tags: ["italian"],
            createdAt: Date(),
            updatedAt: Date()
        ))
    }
}
