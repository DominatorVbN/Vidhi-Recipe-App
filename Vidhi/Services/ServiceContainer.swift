//
//  ServiceContainer.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

/// Dependency injection container with mock/production switching
@MainActor
final class ServiceContainer {
    static let shared = ServiceContainer()
    
    // MARK: - Configuration
    // Set this to true to use mock data, false for production API
    private static let useMockData = true
    
    let httpClient: HTTPClient
    let recipeService: RecipeServiceProtocol
    
    private init() {
        #if DEBUG
        if Self.useMockData {
            httpClient = MockHTTPClient()
            print("✅ Using MockHTTPClient with recipes.json from main bundle")
        } else {
            httpClient = URLSessionHTTPClient()
            print("✅ Using URLSessionHTTPClient (production)")
        }
        #else
        // Always use production in release builds
        httpClient = URLSessionHTTPClient()
        #endif
        
        recipeService = RecipeService(httpClient: httpClient)
    }
}
