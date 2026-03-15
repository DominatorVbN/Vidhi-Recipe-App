//
//  SearchView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct SearchView: View {
    @State private var viewModel: SearchViewModel
    
    init(recipeService: RecipeServiceProtocol? = nil) {
        let service = recipeService ?? ServiceContainer.shared.recipeService
        _viewModel = State(initialValue: SearchViewModel(recipeService: service))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Active filters display
                if viewModel.filter.isActive {
                    activeFiltersView
                }
                
                // Search results
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.searchResults) { recipe in
                            NavigationLink(value: recipe) {
                                RecipeRowView(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding()
                }
                .overlay {
                    if viewModel.isSearching {
                        ProgressView()
                    } else if viewModel.searchResults.isEmpty && !viewModel.searchText.isEmpty {
                        ContentUnavailableView.search(text: viewModel.searchText)
                    } else if viewModel.searchResults.isEmpty && viewModel.searchText.isEmpty && !viewModel.filter.isActive {
                        ContentUnavailableView(
                            "Search Recipes",
                            systemImage: "magnifyingglass",
                            description: Text("Enter a search term or use filters to find recipes")
                        )
                    }
                }
            }
            .navigationTitle("Search")
            .searchable(text: $viewModel.searchText, prompt: "Search recipes...")
            .onChange(of: viewModel.searchText) { _, _ in
                viewModel.send(.search)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.send(.toggleFilterSheet)
                    } label: {
                        Image(systemName: viewModel.filter.isActive
                            ? "line.3.horizontal.decrease.circle.fill"
                            : "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .sheet(isPresented: $viewModel.isFilterSheetPresented) {
                FilterSheet(filter: $viewModel.filter) {
                    viewModel.send(.search)
                }
            }
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipe: recipe)
            }
        }
    }
    
    private var activeFiltersView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(viewModel.filter.includeIngredients, id: \.self) { ingredient in
                    FilterChipView(text: "+\(ingredient)", style: .include) {
                        viewModel.send(.removeIncludeIngredient(ingredient))
                    }
                }
                ForEach(viewModel.filter.excludeIngredients, id: \.self) { ingredient in
                    FilterChipView(text: "-\(ingredient)", style: .exclude) {
                        viewModel.send(.removeExcludeIngredient(ingredient))
                    }
                }
                if viewModel.filter.vegetarianOnly {
                    FilterChipView(text: "Vegetarian", style: .dietary) {
                        viewModel.filter.vegetarianOnly = false
                        viewModel.send(.search)
                    }
                }
                if viewModel.filter.servingsRange != 1...12 {
                    FilterChipView(
                        text: "Servings: \(viewModel.filter.servingsRange.lowerBound)-\(viewModel.filter.servingsRange.upperBound)",
                        style: .dietary
                    ) {
                        viewModel.filter.servingsRange = 1...12
                        viewModel.send(.search)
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
    SearchView()
}
