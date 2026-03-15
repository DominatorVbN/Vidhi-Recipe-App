//
//  IngredientsSection.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct IngredientsSection: View {
    let ingredients: [Ingredient]
    let scaleFactor: Double
    let viewModel: RecipeDetailViewModel
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ingredients")
                .font(.title2.bold())
                .padding(.horizontal)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(ingredients) { ingredient in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(.secondary)
                            .padding(.top, 6)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(viewModel.scaledQuantity(for: ingredient))
                                    .fontWeight(.medium)
                                Text(ingredient.unit)
                                Text(ingredient.name)
                            }
                            
                            if let notes = ingredient.notes {
                                Text(notes)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    if ingredient.id != ingredients.last?.id {
                        Divider()
                            .padding(.leading, 32)
                    }
                }
            }
            .padding(.vertical, 8)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
        }
    }
}
