//
//  RecipeService.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation
import ElegantAPI

protocol RecipeServiceProtocol: Sendable {
    func fetchRecipes() async throws -> [Recipe]
    func fetchRecipe(id: UUID) async throws -> Recipe
    func searchRecipes(query: String, filter: SearchFilter) async throws -> [Recipe]
}

enum ServiceError: Error {
    case invalidRequest
    case decodingError
    case networkError(Error)
}

final class RecipeService: RecipeServiceProtocol {
    private let httpClient: HTTPClient
    private let decoder: JSONDecoder
    
    init(httpClient: HTTPClient) {
        self.httpClient = httpClient
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
    }
    
    func fetchRecipes() async throws -> [Recipe] {
        guard let request = RecipeAPI.listRecipes.getURLRequest() else {
            throw ServiceError.invalidRequest
        }
        
        do {
            let (data, _) = try await httpClient.data(for: request)
            return try decoder.decode([Recipe].self, from: data)
        } catch is DecodingError {
            throw ServiceError.decodingError
        } catch {
            throw ServiceError.networkError(error)
        }
    }
    
    func fetchRecipe(id: UUID) async throws -> Recipe {
        guard let request = RecipeAPI.getRecipe(id: id).getURLRequest() else {
            throw ServiceError.invalidRequest
        }
        
        do {
            let (data, _) = try await httpClient.data(for: request)
            return try decoder.decode(Recipe.self, from: data)
        } catch is DecodingError {
            throw ServiceError.decodingError
        } catch {
            throw ServiceError.networkError(error)
        }
    }
    
    func searchRecipes(query: String, filter: SearchFilter) async throws -> [Recipe] {
        guard let request = RecipeAPI.searchRecipes(query: query, filter: filter).getURLRequest() else {
            throw ServiceError.invalidRequest
        }
        
        do {
            let (data, _) = try await httpClient.data(for: request)
            return try decoder.decode([Recipe].self, from: data)
        } catch let error as DecodingError {
            throw ServiceError.decodingError
        } catch {
            throw ServiceError.networkError(error)
        }
    }
}
