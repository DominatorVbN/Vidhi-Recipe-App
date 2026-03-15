//
//  FilterSheet.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct FilterSheet: View {
    @Binding var filter: SearchFilter
    let onApply: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var includeIngredientText = ""
    @State private var excludeIngredientText = ""
    
    var body: some View {
        NavigationStack {
            Form {
                // Vegetarian filter
                Section("Dietary") {
                    Toggle("Vegetarian Only", isOn: $filter.vegetarianOnly)
                }
                
                // Servings range
                Section("Servings") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("\(filter.servingsRange.lowerBound) - \(filter.servingsRange.upperBound) servings")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        HStack {
                            Text("\(filter.servingsRange.lowerBound)")
                                .frame(width: 30)
                            Slider(
                                value: Binding(
                                    get: { Double(filter.servingsRange.lowerBound) },
                                    set: { newValue in
                                        let lower = min(Int(newValue), filter.servingsRange.upperBound - 1)
                                        filter.servingsRange = lower...filter.servingsRange.upperBound
                                    }
                                ),
                                in: 1...12,
                                step: 1
                            )
                            Text("\(filter.servingsRange.upperBound)")
                                .frame(width: 30)
                        }
                        
                        HStack {
                            Text("Max:")
                            Slider(
                                value: Binding(
                                    get: { Double(filter.servingsRange.upperBound) },
                                    set: { newValue in
                                        let upper = max(Int(newValue), filter.servingsRange.lowerBound + 1)
                                        filter.servingsRange = filter.servingsRange.lowerBound...upper
                                    }
                                ),
                                in: 1...12,
                                step: 1
                            )
                        }
                    }
                }
                
                // Include ingredients
                Section {
                    HStack {
                        TextField("e.g., tomato", text: $includeIngredientText)
                        Button("Add") {
                            if !includeIngredientText.isEmpty {
                                let trimmed = includeIngredientText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                                if !filter.includeIngredients.contains(trimmed) {
                                    filter.includeIngredients.append(trimmed)
                                }
                                includeIngredientText = ""
                            }
                        }
                        .disabled(includeIngredientText.isEmpty)
                    }
                    
                    ForEach(filter.includeIngredients, id: \.self) { ingredient in
                        HStack {
                            Text(ingredient)
                            Spacer()
                            Button(role: .destructive) {
                                filter.includeIngredients.removeAll { $0 == ingredient }
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                } header: {
                    Text("Include Ingredients")
                } footer: {
                    Text("Recipes must contain all of these ingredients")
                }
                
                // Exclude ingredients
                Section {
                    HStack {
                        TextField("e.g., nuts", text: $excludeIngredientText)
                        Button("Add") {
                            if !excludeIngredientText.isEmpty {
                                let trimmed = excludeIngredientText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                                if !filter.excludeIngredients.contains(trimmed) {
                                    filter.excludeIngredients.append(trimmed)
                                }
                                excludeIngredientText = ""
                            }
                        }
                        .disabled(excludeIngredientText.isEmpty)
                    }
                    
                    ForEach(filter.excludeIngredients, id: \.self) { ingredient in
                        HStack {
                            Text(ingredient)
                            Spacer()
                            Button(role: .destructive) {
                                filter.excludeIngredients.removeAll { $0 == ingredient }
                            } label: {
                                Image(systemName: "trash")
                            }
                        }
                    }
                } header: {
                    Text("Exclude Ingredients")
                } footer: {
                    Text("Recipes must not contain any of these ingredients")
                }
                
                // Instruction search
                Section {
                    TextField("e.g., marinate", text: $filter.instructionSearchText)
                } header: {
                    Text("Instruction Search")
                } footer: {
                    Text("Search for specific cooking techniques or steps")
                }
                
                // Reset button
                Section {
                    Button("Reset All Filters", role: .destructive) {
                        filter = SearchFilter()
                    }
                    .disabled(!filter.isActive)
                }
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply()
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    FilterSheet(filter: .constant(SearchFilter())) {
        print("Applied")
    }
}
