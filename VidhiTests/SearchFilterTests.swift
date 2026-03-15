//
//  SearchFilterTests.swift
//  VidhiTests
//
//  Created by Amit on 16/3/26.
//

import Testing
import Foundation
@testable import Vidhi

@Suite("SearchFilter Tests")
struct SearchFilterTests {
    
    @Test("Default filter is not active")
    func testDefaultFilterInactive() {
        // Given
        let filter = SearchFilter()
        
        // Then
        #expect(filter.isActive == false)
        #expect(filter.activeFilterCount == 0)
    }
    
    @Test("Vegetarian filter makes filter active")
    func testVegetarianFilterActive() {
        // Given
        var filter = SearchFilter()
        
        // When
        filter.vegetarianOnly = true
        
        // Then
        #expect(filter.isActive == true)
        #expect(filter.activeFilterCount == 1)
    }
    
    @Test("Servings range filter makes filter active")
    func testServingsRangeActive() {
        // Given
        var filter = SearchFilter()
        
        // When
        filter.servingsRange = 2...6
        
        // Then
        #expect(filter.isActive == true)
        #expect(filter.activeFilterCount == 1)
    }
    
    @Test("Include ingredients makes filter active")
    func testIncludeIngredientsActive() {
        // Given
        var filter = SearchFilter()
        
        // When
        filter.includeIngredients = ["tomato", "cheese"]
        
        // Then
        #expect(filter.isActive == true)
        #expect(filter.activeFilterCount == 2)
    }
    
    @Test("Exclude ingredients makes filter active")
    func testExcludeIngredientsActive() {
        // Given
        var filter = SearchFilter()
        
        // When
        filter.excludeIngredients = ["nuts", "dairy"]
        
        // Then
        #expect(filter.isActive == true)
        #expect(filter.activeFilterCount == 2)
    }
    
    @Test("Instruction search makes filter active")
    func testInstructionSearchActive() {
        // Given
        var filter = SearchFilter()
        
        // When
        filter.instructionSearchText = "marinate"
        
        // Then
        #expect(filter.isActive == true)
        #expect(filter.activeFilterCount == 1)
    }
    
    @Test("Multiple filters count correctly")
    func testMultipleFiltersCount() {
        // Given
        var filter = SearchFilter()
        
        // When
        filter.vegetarianOnly = true
        filter.servingsRange = 2...6
        filter.includeIngredients = ["tomato"]
        filter.excludeIngredients = ["nuts", "gluten"]
        filter.instructionSearchText = "bake"
        
        // Then
        #expect(filter.isActive == true)
        #expect(filter.activeFilterCount == 6) // 1 + 1 + 1 + 2 + 1
    }
    
    @Test("Filter equality works correctly")
    func testFilterEquality() {
        // Given
        var filter1 = SearchFilter()
        var filter2 = SearchFilter()
        
        // Then - default filters are equal
        #expect(filter1 == filter2)
        
        // When
        filter1.vegetarianOnly = true
        
        // Then - modified filter is not equal
        #expect(filter1 != filter2)
        
        // When
        filter2.vegetarianOnly = true
        
        // Then - same modifications are equal
        #expect(filter1 == filter2)
    }
}
