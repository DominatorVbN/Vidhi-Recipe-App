//
//  SearchFilter.swift
//  Vidhi
//
//  Created by Amit on 16/3/26.
//

import Foundation

struct SearchFilter: Equatable, Sendable {
    var vegetarianOnly: Bool = false
    var servingsRange: ClosedRange<Int> = 1...12
    var includeIngredients: [String] = []
    var excludeIngredients: [String] = []
    var instructionSearchText: String = ""
    
    var isActive: Bool {
        vegetarianOnly ||
        servingsRange != 1...12 ||
        !includeIngredients.isEmpty ||
        !excludeIngredients.isEmpty ||
        !instructionSearchText.isEmpty
    }
    
    var activeFilterCount: Int {
        var count = 0
        if vegetarianOnly { count += 1 }
        if servingsRange != 1...12 { count += 1 }
        count += includeIngredients.count
        count += excludeIngredients.count
        if !instructionSearchText.isEmpty { count += 1 }
        return count
    }
}
