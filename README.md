# Vidhi - Recipe Browsing App

A native iOS application for browsing and searching cooking recipes, built with SwiftUI and targeting iOS 26+.

## Overview

Vidhi (Sanskrit for "method/procedure") is a recipe browsing app that demonstrates modern iOS development practices including:
- **MVVM architecture** with action-driven ViewModels using the `@Observable` macro
- **iOS 26 Liquid Glass design system** for a modern, translucent UI
- **Protocol-oriented networking** for easy testing and mocking
- **ElegantAPI** integration for declarative endpoint definitions

## Features

- 📱 Browse 15 diverse international recipes
- 🔍 Advanced search with multiple filters:
  - Text search across title and description
  - Vegetarian filter
  - Servings range filter (1-12)
  - Include/exclude ingredients (partial matching)
  - Search within cooking instructions
- 🍽️ View detailed recipe information with scalable servings
- ✨ iOS 26 Liquid Glass UI with smooth animations
- 🧪 Mock data support for development and testing

## Requirements

- Xcode 16.0+
- iOS 26.0+
- Swift 6.0+

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd Vidhi
```

### 2. Add ElegantAPI Swift Package

1. Open `Vidhi.xcodeproj` in Xcode
2. Go to **File > Add Package Dependencies...**
3. Enter: `https://github.com/DominatorVbN/ElegantAPI`
4. Click **Add Package**
5. Select the **Vidhi** target and click **Add Package**

### 3. Add Mock Data File (if not already added)

The `recipes.json` file should already be in the project. If it's missing:

1. In Project Navigator, right-click on the **Vidhi** folder
2. Select **Add Files to "Vidhi"...**
3. Select `Vidhi/recipes.json`
4. Ensure **Vidhi** target is checked
5. Click **Add**

### 4. Enable Mock Data (Development)

1. **Product > Scheme > Edit Scheme...**
2. Select **Run** > **Arguments** tab
3. Add Environment Variable:
   - Name: `USE_MOCK_DATA`
   - Value: `YES`
4. Click **Close**

### 5. Build and Run

```
⌘B to build
⌘R to run
```

## Architecture

### High-Level Overview

```
┌─────────────────────────────────────────────┐
│              Views (SwiftUI)                │
│  - MainTabView, RecipeListView, SearchView  │
└──────────────────┬──────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────┐
│          ViewModels (@Observable)           │
│    - RecipeListViewModel (Action-Driven)    │
│    - SearchViewModel (Action-Driven)        │
│    - RecipeDetailViewModel (Action-Driven)  │
└──────────────────┬──────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────┐
│         Services (Business Logic)           │
│         - RecipeService (Protocol)          │
└──────────────────┬──────────────────────────┘
                   │
                   ▼
┌─────────────────────────────────────────────┐
│         Networking (Abstraction)            │
│  - HTTPClient Protocol                      │
│  - URLSessionHTTPClient (Production)        │
│  - MockHTTPClient (Development/Testing)     │
│  - RecipeAPI (ElegantAPI endpoints)         │
└─────────────────────────────────────────────┘
```

### Key Design Patterns

#### 1. Action-Driven ViewModels

All ViewModels use an `Action` enum to handle state changes:

```swift
@Observable
final class RecipeListViewModel {
    enum Action {
        case loadRecipes
        case refresh
        case selectRecipe(Recipe)
    }
    
    func send(_ action: Action) {
        // Handle action
    }
}
```

**Benefits:**
- Clear API surface
- Testable (actions are discrete events)
- Easy to trace state changes

#### 2. Protocol Abstraction Over URLSession

The `HTTPClient` protocol allows swapping between production and mock implementations:

```swift
protocol HTTPClient: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}
```

**Implementations:**
- `URLSessionHTTPClient` - Production, uses `URLSession`
- `MockHTTPClient` - Development, loads from `recipes.json` in main bundle

#### 3. Dependency Injection via ServiceContainer

```swift
@MainActor
final class ServiceContainer {
    static let shared = ServiceContainer()
    
    let httpClient: HTTPClient
    let recipeService: RecipeServiceProtocol
    
    private init() {
        #if DEBUG
        if ProcessInfo.processInfo.environment["USE_MOCK_DATA"] == "YES" {
            httpClient = MockHTTPClient()
        } else {
            httpClient = URLSessionHTTPClient()
        }
        #else
        httpClient = URLSessionHTTPClient()
        #endif
    }
}
```

**Benefits:**
- Single source of truth for dependencies
- Scheme-based configuration
- Easy testing with mock implementations

## API Schema

### Recipe JSON Structure

```json
{
  "id": "uuid",
  "title": "Recipe Name",
  "description": "Brief description",
  "imageName": "fork.knife",
  "servings": 4,
  "prepTimeMinutes": 20,
  "cookTimeMinutes": 35,
  "dietary": {
    "isVegetarian": true,
    "isVegan": false,
    "isGlutenFree": true,
    "isDairyFree": false
  },
  "ingredients": [
    {
      "id": "uuid",
      "name": "Ingredient",
      "quantity": 2.5,
      "unit": "cups",
      "notes": "optional"
    }
  ],
  "instructions": [
    {
      "stepNumber": 1,
      "description": "Step text",
      "durationMinutes": 10
    }
  ],
  "tags": ["dinner", "quick"]
}
```

## Search Filter Logic

### Filter Combination (AND Logic)

All active filters are combined with **AND** logic - a recipe must match ALL criteria:

```
Recipe matches IF:
  ✓ Text appears in title/description AND
  ✓ Is vegetarian (if filter enabled) AND
  ✓ Servings in range AND
  ✓ Contains ALL include ingredients AND
  ✓ Contains NONE of the exclude ingredients AND
  ✓ Instructions contain search text
```

### Ingredient Matching

**Partial matching** is used for flexibility:

- **Include "tomato"** → Matches: "tomato", "tomatoes", "cherry tomatoes", "tomato puree"
- **Exclude "nut"** → Excludes: "peanut", "walnut", "coconut", "nutmeg"

This is intentionally inclusive for allergies and dietary restrictions.

## Design Decisions

### UI/UX Choices

1. **Two-tab layout** - Simplified navigation (Recipes + Search)
2. **Bottom search tab** - iOS 26 pattern using `Tab(role: .search)`
3. **SF Symbols for images** - No external dependencies, consistent across devices
4. **Material backgrounds** - Applied to recipe cards for depth

### Technical Choices

1. **No over-engineering** - Team of 2, pragmatic and maintainable
2. **@Observable macro** - Modern SwiftUI state management
3. **Action-driven VMs** - Clearer API, better testability
4. **Main bundle for mocks** - Simple, no separate bundle complexity

## Known Limitations

1. **Search is client-side** - In mock mode, filtering happens in-app (production would be server-side)
2. **No image caching** - Using SF Symbols for mock data
3. **No persistence** - No favorites or history (intentionally simplified)
4. **Mock returns all recipes** - Doesn't differentiate between endpoints

## Future Enhancements

- Server-side search with pagination
- SwiftData for favorites and meal planning
- Real recipe images with caching
- Nutrition information
- User-generated recipes
- Shopping list generation
- Print recipe functionality
- Share via ShareLink

## Testing

### Run Unit Tests

```
Product > Test (⌘U)
```

Tests cover:
- ViewModel action handling
- RecipeService with MockHTTPClient
- Search filter logic (AND combination)
- Servings scaling calculations
- Filter equality and active state

### Manual Testing Checklist

With `USE_MOCK_DATA=YES`:

- [ ] Recipe list loads 15 recipes from mock data
- [ ] Pull-to-refresh works
- [ ] Search with text query returns filtered results
- [ ] Vegetarian filter excludes non-vegetarian recipes
- [ ] Servings range filter works correctly
- [ ] Include ingredients (partial match) works
- [ ] Exclude ingredients (partial match) works
- [ ] Multiple filters combine with AND logic
- [ ] Recipe detail shows all information
- [ ] Servings scaling is mathematically correct
- [ ] Tab bar and navigation render correctly

## Project Structure

```
Vidhi/
├── Models/              # Domain models
│   ├── Recipe.swift
│   ├── Ingredient.swift
│   └── SearchFilter.swift
├── ViewModels/          # @Observable ViewModels
│   ├── RecipeListViewModel.swift
│   ├── RecipeDetailViewModel.swift
│   └── SearchViewModel.swift
├── Views/               # SwiftUI views
│   ├── MainTabView.swift
│   ├── RecipeList/
│   │   ├── RecipeListView.swift
│   │   └── RecipeRowView.swift
│   ├── RecipeDetail/
│   │   ├── RecipeDetailView.swift
│   │   ├── IngredientsSection.swift
│   │   └── InstructionsSection.swift
│   ├── Search/
│   │   ├── SearchView.swift
│   │   ├── FilterSheet.swift
│   │   └── FilterChipView.swift
│   └── Components/
│       └── ServingsStepperView.swift
├── Networking/          # HTTPClient protocol
│   ├── HTTPClient.swift
│   ├── URLSessionHTTPClient.swift
│   ├── MockHTTPClient.swift
│   └── Endpoints/
│       └── RecipeAPI.swift
├── Services/            # Business logic
│   ├── RecipeService.swift
│   └── ServiceContainer.swift
└── recipes.json         # Mock data (15 recipes)

VidhiTests/
├── RecipeListViewModelTests.swift
├── RecipeDetailViewModelTests.swift
└── SearchFilterTests.swift
```

## Mock Data

The app includes 15 diverse international recipes:

1. Classic Margherita Pizza (Italian)
2. Palak Paneer (Indian)
3. Greek Salad (Mediterranean)
4. Creamy Tomato Soup (Comfort Food)
5. Avocado Toast with Poached Egg (Breakfast)
6. Chocolate Lava Cake (Dessert)
7. Pad Thai (Thai)
8. Chicken Tacos (Mexican)
9. Grilled Salmon with Lemon (Seafood)
10. Quinoa Buddha Bowl (Vegan)
11. Beef Stir Fry (Asian)
12. Mushroom Risotto (Italian)
13. Banana Pancakes (Breakfast)
14. Caprese Salad (Italian)
15. Vegetable Curry (Indian/Vegan)

## Credits

- **ElegantAPI** - [github.com/DominatorVbN/ElegantAPI](https://github.com/DominatorVbN/ElegantAPI)
- **iOS 26 APIs** - Apple's latest SwiftUI and design patterns

## License

MIT License - See LICENSE file for details
