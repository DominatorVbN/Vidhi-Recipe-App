//
//  MainTabView.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: TabIdentifier = .recipes
    
    enum TabIdentifier: Hashable {
        case recipes
        case search
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Recipes", systemImage: "book.pages", value: .recipes) {
                RecipeListView()
            }
            
            Tab(value: .search, role: .search) {
                SearchView()
            }
        }
    }
}

#Preview {
    MainTabView()
}
