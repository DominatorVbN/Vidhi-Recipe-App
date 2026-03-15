//
//  SearchViewModel.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation
import Observation

@Observable
final class SearchViewModel {
    // MARK: - State
    private(set) var searchResults: [Recipe] = []
    private(set) var isSearching = false
    private(set) var error: Error?
    
    var searchText: String = ""
    var filter: SearchFilter = SearchFilter()
    var isFilterSheetPresented = false
    
    // MARK: - Dependencies
    private let recipeService: RecipeServiceProtocol
    private var searchTask: Task<Void, Never>?
    
    // MARK: - Actions
    enum Action {
        case search
        case clearSearch
        case updateFilter(SearchFilter)
        case toggleFilterSheet
        case removeIncludeIngredient(String)
        case removeExcludeIngredient(String)
        case addIncludeIngredient(String)
        case addExcludeIngredient(String)
    }
    
    init(recipeService: RecipeServiceProtocol) {
        self.recipeService = recipeService
    }
    
    @MainActor
    func send(_ action: Action) {
        switch action {
        case .search:
            performSearch()
            
        case .clearSearch:
            searchText = ""
            searchResults = []
            filter = SearchFilter()
            
        case .updateFilter(let newFilter):
            filter = newFilter
            performSearch()
            
        case .toggleFilterSheet:
            isFilterSheetPresented.toggle()
            
        case .removeIncludeIngredient(let ingredient):
            filter.includeIngredients.removeAll { $0 == ingredient }
            performSearch()
            
        case .removeExcludeIngredient(let ingredient):
            filter.excludeIngredients.removeAll { $0 == ingredient }
            performSearch()
            
        case .addIncludeIngredient(let ingredient):
            let trimmed = ingredient.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && !filter.includeIngredients.contains(trimmed) {
                filter.includeIngredients.append(trimmed)
                performSearch()
            }
            
        case .addExcludeIngredient(let ingredient):
            let trimmed = ingredient.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if !trimmed.isEmpty && !filter.excludeIngredients.contains(trimmed) {
                filter.excludeIngredients.append(trimmed)
                performSearch()
            }
        }
    }
    
    @MainActor
    private func performSearch() {
        searchTask?.cancel()
        
        guard !searchText.isEmpty || filter.isActive else {
            searchResults = []
            return
        }
        
        isSearching = true
        error = nil
        
        searchTask = Task {
            do {
                try await Task.sleep(for: .milliseconds(300)) // Debounce
                
                guard !Task.isCancelled else { return }
                
                searchResults = try await recipeService.searchRecipes(
                    query: searchText,
                    filter: filter
                )
            } catch {
                if !Task.isCancelled {
                    self.error = error
                }
            }
            isSearching = false
        }
    }
}
