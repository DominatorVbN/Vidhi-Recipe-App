//
//  RecipeAPI.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation
import ElegantAPI

enum RecipeAPI {
    case listRecipes
    case getRecipe(id: UUID)
    case searchRecipes(query: String, filter: SearchFilter)
}

extension RecipeAPI: API {
    var baseURL: URL {
        URL(string: "https://api.vidhi.app/v1")!
    }
    
    var path: String {
        switch self {
        case .listRecipes:
            return "/recipes"
        case .getRecipe(let id):
            return "/recipes/\(id.uuidString)"
        case .searchRecipes:
            return "/recipes/search"
        }
    }
    
    var method: ElegantAPI.Method {
        switch self {
        case .listRecipes, .getRecipe:
            return .get
        case .searchRecipes:
            return .post
        }
    }
    
    var task: Task {
        switch self {
        case .listRecipes, .getRecipe:
            return .requestPlain
        case .searchRecipes(let query, let filter):
            let parameters: [String: Any] = [
                "query": query,
                "vegetarianOnly": filter.vegetarianOnly,
                "minServings": filter.servingsRange.lowerBound,
                "maxServings": filter.servingsRange.upperBound,
                "includeIngredients": filter.includeIngredients,
                "excludeIngredients": filter.excludeIngredients,
                "instructionSearch": filter.instructionSearchText
            ]
            return .requestParameters(parameters: parameters, encoding: .JSONEncoded)
        }
    }
    
    var headers: [String: String]? {
        ["Content-Type": "application/json"]
    }
    
    var sampleData: Data {
        Data()
    }
}
