//
//  RecipeRowView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct RecipeRowView: View {
    let recipe: Recipe
    
    var body: some View {
        HStack(spacing: 16) {
            // SF Symbol image placeholder
            Image(systemName: recipe.imageName)
                .font(.system(size: 40))
                .foregroundStyle(.tint)
                .frame(width: 80, height: 80)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.title)
                    .font(.headline)
                    .lineLimit(2)
                
                Text(recipe.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                
                HStack(spacing: 12) {
                    Label("\(recipe.servings)", systemImage: "person.2")
                    Label("\(recipe.totalTimeMinutes) min", systemImage: "clock")
                    if recipe.dietary.isVegetarian {
                        Image(systemName: "leaf.fill")
                            .foregroundStyle(.green)
                    }
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
                .font(.caption)
        }
        .padding()
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}

#Preview {
    RecipeRowView(recipe: Recipe(
        id: UUID(),
        title: "Margherita Pizza",
        description: "Classic Italian pizza with fresh mozzarella and basil",
        imageName: "fork.knife",
        servings: 4,
        prepTimeMinutes: 20,
        cookTimeMinutes: 15,
        dietary: DietaryInfo(isVegetarian: true, isVegan: false, isGlutenFree: false, isDairyFree: false),
        ingredients: [],
        instructions: [],
        tags: ["italian"],
        createdAt: Date(),
        updatedAt: Date()
    ))
    .padding()
}
