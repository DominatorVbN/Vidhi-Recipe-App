//
//  RecipeListView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct RecipeListView: View {
    @State private var viewModel: RecipeListViewModel
    @State private var navigationPath = NavigationPath()
    @State private var searchText = ""
    @State private var filter = SearchFilter()
    @State private var isFilterSheetPresented = false
    
    init(recipeService: RecipeServiceProtocol? = nil) {
        let service = recipeService ?? ServiceContainer.shared.recipeService
        _viewModel = State(initialValue: RecipeListViewModel(recipeService: service))
    }
    
    var filteredRecipes: [Recipe] {
        var recipes = viewModel.recipes
        
        // Apply search text filter
        if !searchText.isEmpty {
            recipes = recipes.filter { recipe in
                recipe.title.localizedCaseInsensitiveContains(searchText) ||
                recipe.description.localizedCaseInsensitiveContains(searchText) ||
                recipe.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        // Apply filters
        if filter.vegetarianOnly {
            recipes = recipes.filter { $0.dietary.isVegetarian }
        }
        
        if filter.servingsRange != 1...12 {
            recipes = recipes.filter { filter.servingsRange.contains($0.servings) }
        }
        
        if !filter.includeIngredients.isEmpty {
            recipes = recipes.filter { recipe in
                filter.includeIngredients.allSatisfy { searchTerm in
                    recipe.ingredients.contains { ingredient in
                        ingredient.name.localizedCaseInsensitiveContains(searchTerm)
                    }
                }
            }
        }
        
        if !filter.excludeIngredients.isEmpty {
            recipes = recipes.filter { recipe in
                filter.excludeIngredients.allSatisfy { searchTerm in
                    !recipe.ingredients.contains { ingredient in
                        ingredient.name.localizedCaseInsensitiveContains(searchTerm)
                    }
                }
            }
        }
        
        if !filter.instructionSearchText.isEmpty {
            recipes = recipes.filter { recipe in
                recipe.instructions.contains { instruction in
                    instruction.description.localizedCaseInsensitiveContains(filter.instructionSearchText)
                }
            }
        }
        
        return recipes
    }
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            VStack(spacing: 0) {
                // Active filters display
                if filter.isActive {
                    activeFiltersView
                }
                
                // Recipe list
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(filteredRecipes) { recipe in
                            NavigationLink(value: recipe) {
                                RecipeRowView(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
                .overlay {
                    if viewModel.isLoading && viewModel.recipes.isEmpty {
                        ProgressView()
                    } else if filteredRecipes.isEmpty && !viewModel.recipes.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    }
                }
            }
            .navigationTitle("Recipes")
            .searchable(text: $searchText, prompt: "Search recipes...")
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipe: recipe)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        isFilterSheetPresented = true
                    } label: {
                        Image(systemName: filter.isActive
                            ? "line.3.horizontal.decrease.circle.fill"
                            : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $isFilterSheetPresented) {
                FilterSheet(filter: $filter) {
                    // Filters auto-apply via binding
                }
            }
            .refreshable {
                viewModel.send(.refresh)
            }
            .task {
                viewModel.send(.loadRecipes)
            }
        }
    }
    
    private var activeFiltersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(filter.includeIngredients, id: \.self) { ingredient in
                    FilterChipView(text: "+\(ingredient)", style: .include) {
                        filter.includeIngredients.removeAll { $0 == ingredient }
                    }
                }
                ForEach(filter.excludeIngredients, id: \.self) { ingredient in
                    FilterChipView(text: "-\(ingredient)", style: .exclude) {
                        filter.excludeIngredients.removeAll { $0 == ingredient }
                    }
                }
                if filter.vegetarianOnly {
                    FilterChipView(text: "Vegetarian", style: .dietary) {
                        filter.vegetarianOnly = false
                    }
                }
                if filter.servingsRange != 1...12 {
                    FilterChipView(
                        text: "Servings: \(filter.servingsRange.lowerBound)-\(filter.servingsRange.upperBound)",
                        style: .dietary
                    ) {
                        filter.servingsRange = 1...12
                    }
                }
                if !filter.instructionSearchText.isEmpty {
                    FilterChipView(text: "Instructions: \(filter.instructionSearchText)", style: .dietary) {
                        filter.instructionSearchText = ""
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
        .background(.ultraThinMaterial)
    }
}

#Preview {
    RecipeListView()
}
