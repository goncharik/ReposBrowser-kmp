# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ReposBrowser is a Kotlin Multiplatform (KMP) project targeting Android and iOS platforms. It uses Compose Multiplatform for shared UI and Apollo GraphQL client to interact with the GitHub API.

**Package:** `com.honcharenko.reposbrowser`

## Key Technologies

- **Kotlin Multiplatform** - Shared business logic and UI across platforms
- **Compose Multiplatform** - Declarative UI framework (Material3)
- **Apollo GraphQL** (v4.3.3) - GitHub GraphQL API client
- **Lifecycle ViewModel & Runtime Compose** - State management
- **Target Platforms:** Android (minSdk 24, targetSdk 36), iOS (arm64 & Simulator arm64)

## Build Commands

### Android

```bash
# Build debug APK
./gradlew :composeApp:assembleDebug

# Build release APK
./gradlew :composeApp:assembleRelease

# Run tests
./gradlew :composeApp:testDebugUnitTest

# Run all checks (lint, test, etc.)
./gradlew check
```

### iOS

iOS builds require Xcode. Open `iosApp/iosApp.xcodeproj` in Xcode and build from there.

### General

```bash
# Clean build
./gradlew clean

# Full build (all platforms)
./gradlew build

# Sync Gradle and download dependencies
./gradlew --refresh-dependencies
```

## Project Structure

```
composeApp/src/
├── commonMain/        # Shared code for all platforms
│   ├── kotlin/        # Shared Kotlin code
│   │   └── com/honcharenko/reposbrowser/
│   │       ├── config/      # Configuration (Secrets)
│   │       ├── ui/screens/  # Shared Compose screens
│   │       ├── ui/components/ # Shared Compose components
│   │       ├── ui/theme/    # App theme
│   │       ├── viewmodel/   # ViewModels
│   │       ├── data/        # Data layer (API, Local, Models, Repositories)
│   │       ├── di/          # Dependency Injection
│   │       ├── App.kt       # Main app composable
│   │       ├── Platform.kt  # Platform abstractions
│   │       └── Greeting.kt  # Example shared logic
│   └── composeResources/    # Shared UI resources
├── androidMain/       # Android-specific code
│   └── kotlin/com/honcharenko/reposbrowser/
│       ├── Navigation.kt     # Android navigation setup
│       ├── MainActivity.kt   # Android app entry point
│       └── data/local/       # Android SQLite driver
├── iosMain/           # iOS-specific code
│   └── kotlin/com/honcharenko/reposbrowser/
│       ├── MainViewController.kt  # iOS view controllers
│       └── data/local/       # iOS SQLite driver
└── commonTest/        # Shared tests

iosApp/                # iOS app entry point
├── iosApp/
│   ├── iOSApp.swift          # SwiftUI app entry
│   └── ContentView.swift     # SwiftUI TabView navigation
└── iosApp.xcodeproj
```

## GitHub Token Configuration

This app requires a GitHub Personal Access Token to use the GitHub GraphQL API.

**Setup Steps:**

1. Generate token at https://github.com/settings/tokens
   - Token type: "Classic"
   - Required scope: `public_repo`
2. Create `composeApp/src/commonMain/kotlin/com/honcharenko/reposbrowser/config/Secrets.kt` from `Secrets.example.kt`:
   ```bash
   cd composeApp/src/commonMain/kotlin/com/honcharenko/reposbrowser/config/
   cp Secrets.example.kt Secrets.kt
   ```
3. Replace `YOUR_GITHUB_TOKEN_HERE` with your actual token in `Secrets.kt`

**Important:** `Secrets.kt` is gitignored and should never be committed.

## Data Layer Architecture

### Overview

The project implements a clean, layered architecture with clear separation of concerns:

```
UI Layer (Compose)
    ↓
ViewModel Layer
    ↓
Repository Pattern (Domain)
    ↓
Data Layer
├── API Data (Apollo GraphQL)
└── Local Data (SQLDelight)
```

### Key Components

#### 1. **API Layer** (`data/api/`)
- **ApolloClientFactory**: Creates configured Apollo client for GitHub GraphQL API
  - Handles authentication with GitHub token from `Secrets.kt`
  - Configured for `https://api.github.com/graphql` endpoint

- **GitHubApiClient**: Wrapper around Apollo client providing:
  - `searchRepositories()` - Search GitHub repos with pagination support
  - `getRepositoryDetails()` - Get comprehensive repository information
  - Error handling and response validation

#### 2. **Local Storage** (`data/local/`)
- **FavoritesDatabase**: SQLDelight wrapper providing:
  - Suspend functions for database operations
  - Flow-based reactive queries for real-time updates
  - CRUD operations for managing favorites
  - Methods: `getAllFavoritesFlow()`, `isFavoriteFlow()`, `getFavoritesCountFlow()`

- **Favorites.sq**: SQLDelight schema defining:
  - `Favorite` table with repository metadata
  - Pre-generated queries: `selectAll`, `selectById`, `isFavorite`, `insertOrReplace`, `deleteById`, `deleteAll`, `countAll`

#### 3. **Domain Models** (`data/model/`)
- **Repository**: Simplified model for repository list items
  - Decoupled from Apollo-generated types
  - Contains: id, name, description, stats, owner info, language

- **RepositoryDetails**: Extended model for detail screens
  - Includes watchers, issues, pull requests, license info
  - Nested `Language` data class for programming languages

#### 4. **Repository Pattern** (`data/repository/`)
- **GitHubRepository** (Interface & Impl)
  - Maps Apollo GraphQL responses to domain models
  - Returns `Result<T>` types for safe error handling

- **FavoritesRepository** (Interface & Impl)
  - Manages local favorite repositories
  - Provides both one-time and Flow-based queries
  - Implements toggle functionality for favorites

#### 5. **Dependency Injection** (`di/`)
- **NetworkModule**: Provides Apollo client and GitHub API client
- **DatabaseModule**: Provides SQLDelight driver and FavoritesDatabase
- **RepositoryModule**: Provides repository implementations
- **ViewModelModule**: Placeholder for future ViewModels
- **KoinInit**: Main initialization with platform-specific modules
  - `KoinInit.android.kt`: Provides AndroidSqliteDriver
  - `KoinInit.ios.kt`: Provides NativeSqliteDriver

### Apollo GraphQL Setup

The project has Apollo GraphQL v4.3.3 fully configured and integrated:

**GraphQL Files** (`commonMain/graphql/`)
- `schema.graphqls` - Complete GitHub GraphQL schema (54,681 lines)
- `SearchRepositories.graphql` - Search repositories with pagination
- `GetRepositoryDetails.graphql` - Fetch detailed repository information

**Code Generation**
- Automatically generates Kotlin data classes and query operations
- Generated code located in `build/generated/source/apollo/github/`
- To regenerate: `./gradlew :composeApp:generateApolloSources`

### SQLDelight Setup

SQLDelight v2.1.0 is configured for multiplatform database access:

**Configuration** (`build.gradle.kts`)
```kotlin
sqldelight {
    databases {
        create("ReposBrowserDatabase") {
            packageName.set("com.honcharenko.reposbrowser.data.local")
            srcDirs.setFrom("src/commonMain/sqldelight")
        }
    }
}
```

**Code Generation**
- Generated database interface: `ReposBrowserDatabase.kt`
- Generated implementation: `ReposBrowserDatabaseImpl.kt`
- Location: `build/generated/sqldelight/code/ReposBrowserDatabase/`
- Generated code includes: `favoritesQueries` accessor and schema

**Platform-Specific Drivers**
- Android: `AndroidSqliteDriver` (via Koin)
- iOS: `NativeSqliteDriver` (via Koin)

## Navigation Architecture

The app uses **native navigation** on each platform for optimal user experience:

### Android Navigation (Jetpack Compose Navigation)

**Dependencies:**
- `androidx.navigation:navigation-compose` (v2.9.6)

**Implementation:**
- **File:** `composeApp/src/androidMain/kotlin/.../Navigation.kt`
- **Pattern:** Bottom Navigation with NavHost
- **Screens:** Defined as sealed class `Screen` with routes
- **Entry Point:** `MainActivity.kt` calls `AppNavigation()` composable

**Key Components:**
```kotlin
sealed class Screen(val route: String, val title: String) {
    data object Search : Screen("search", "Search")
    data object Favorites : Screen("favorites", "Favorites")
}

@Composable
fun AppNavigation() {
    // AppTheme wrapper
    // Scaffold with:
    //   - TopAppBar (displays current screen title)
    //   - NavigationBar (bottom tabs)
    //   - NavHost for screen switching
}
```

**Navigation Features:**
- **TopAppBar** at the top displaying current screen title
- Bottom navigation bar with Material3 design
- Icons: `Icons.Default.Search`, `Icons.Default.Star`
- State preservation on tab switching (saveState/restoreState)
- Single top behavior (no duplicate screens in backstack)
- Pop to start destination for clean navigation
- **AppTheme applied** at navigation root level wrapping entire Scaffold
- Dynamic title updates based on current navigation destination

### iOS Navigation (SwiftUI TabView)

**Implementation:**
- **File:** `iosApp/iosApp/ContentView.swift`
- **Pattern:** TabView with NavigationStack per tab
- **Bridge:** `MainViewController.kt` provides Kotlin view controllers to SwiftUI

**Key Components:**

**SwiftUI Side (`ContentView.swift`):**
```swift
struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                SearchComposeView()
                    .navigationTitle("Search")
            }
            .tabItem {
                Label("Search", systemImage: "magnifyingglass")
            }

            NavigationStack {
                FavoritesComposeView()
                    .navigationTitle("Favorites")
            }
            .tabItem {
                Label("Favorites", systemImage: "star.fill")
            }
        }
    }
}
```

**Kotlin Side (`MainViewController.kt`):**
```kotlin
fun SearchViewController(onRepositoryClick: (Repository) -> Unit) = ComposeUIViewController {
    AppTheme {
        SearchScreen(
            onRepositoryClick = onRepositoryClick
        )
    }
}

fun RepoDetailsViewController(repository: Repository) = ComposeUIViewController {
    AppTheme {
        RepoDetailsScreen(
            repository = repository,
            onNavigateBack = { /* SwiftUI handles back navigation */ }
        )
    }
}

fun FavoritesViewController(onRepositoryClick: (Repository) -> Unit) = ComposeUIViewController {
    AppTheme {
        FavoritesScreen(
            onRepositoryClick = onRepositoryClick
        )
    }
}
```

**iOS-Kotlin Lambda Bridging:**
- Kotlin lambdas can be passed directly as parameters to functions from Swift
- Swift sees Kotlin's `Repository` type as `Repository_`
- Callbacks are passed when creating ViewControllers in SwiftUI's `makeUIViewController()`

**Navigation Features:**
- Native iOS TabView with SwiftUI navigation
- Each tab has independent NavigationStack with separate state (`searchSelectedRepository`, `favoritesSelectedRepository`)
- Navigation titles set in SwiftUI (not Compose)
- SF Symbols icons: `magnifyingglass`, `star.fill`
- UIViewControllerRepresentable bridges Compose to SwiftUI
- `.navigationDestination()` modifier used for detail screen navigation
- Toolbar/navigation bar configured in SwiftUI layer
- **AppTheme applied** in each ViewController wrapping the Compose content

### Navigation Best Practices

**Platform-Specific Navigation:**
- Navigation logic stays platform-specific (not in commonMain)
- Compose screens remain agnostic to navigation
- Callbacks passed to screens for navigation events (e.g., `onRepositoryClick`)

**Theme Application:**
- **Android:** `AppTheme` wraps the entire `AppNavigation()` composable at the root level
- **iOS:** Each `ComposeUIViewController` wraps its content with `AppTheme`
- This ensures consistent theming across both platforms
- All screens automatically inherit Material3 theme, typography, and color scheme
- The `App.kt` composable is legacy and not used in navigation (kept for reference)

**Adding New Screens:**

**Android:**
1. Add new route to `Screen` sealed class in `Navigation.kt`
2. Add `composable()` entry in NavHost
3. Add NavigationBarItem if needed for bottom nav
4. Navigate using: `navController.navigate(Screen.NewScreen.route)`

**iOS:**
1. Create new `UIViewControllerRepresentable` wrapper in `ContentView.swift`
2. Create corresponding Kotlin function in `MainViewController.kt` (wrap content with `AppTheme`)
3. Add new tab to TabView or push to NavigationStack
4. Use SwiftUI navigation modifiers (`.navigationDestination`, etc.)

**Completed Enhancements:**
- ✅ Repository details screen navigation (drill-down from search and favorites)
- ✅ Full favorites integration across all screens
- ✅ Separate navigation state per tab to avoid conflicts

**Future Enhancements:**
- Deep linking support
- State preservation on process death
- Shared element transitions (platform-specific)

## Development Notes

### Using the Repository Pattern

#### Accessing GitHub Data

```kotlin
// In ViewModel or business logic
class SearchViewModel(private val gitHubRepository: GitHubRepository) {
    suspend fun search(query: String) {
        gitHubRepository.searchRepositories(query)
            .onSuccess { (repos, hasNextPage) ->
                // Handle repositories
            }
            .onFailure { error ->
                // Handle error
            }
    }

    suspend fun getDetails(owner: String, name: String) {
        gitHubRepository.getRepositoryDetails(owner, name)
            .onSuccess { details ->
                // Handle repository details
            }
            .onFailure { error ->
                // Handle error
            }
    }
}
```

#### Managing Favorites

**Approach: Check favorites on page load, maintain reactive state**

```kotlin
// SearchViewModel - checks favorites for each loaded page
class SearchViewModel(
    private val gitHubRepository: GitHubRepository,
    private val favoritesRepository: FavoritesRepository
) : ViewModel() {
    // Favorites state - map of repository ID to favorite status
    private val _favoritesMap = MutableStateFlow<Map<String, Boolean>>(emptyMap())
    val favoritesMap: StateFlow<Map<String, Boolean>> = _favoritesMap.asStateFlow()

    private fun checkFavoritesForRepositories(repositories: List<Repository>) {
        viewModelScope.launch {
            val updatedMap = _favoritesMap.value.toMutableMap()
            repositories.forEach { repo ->
                updatedMap[repo.id] = favoritesRepository.isFavorite(repo.id)
            }
            _favoritesMap.value = updatedMap
        }
    }

    fun toggleFavorite(repository: Repository) {
        viewModelScope.launch {
            favoritesRepository.toggleFavorite(repository)
                .onSuccess { isFavorited ->
                    // Update map immediately for responsive UI
                    _favoritesMap.value = _favoritesMap.value + (repository.id to isFavorited)
                }
        }
    }
}

// RepoDetailsViewModel - checks favorite status for current repo
class RepoDetailsViewModel(
    private val gitHubRepository: GitHubRepository,
    private val favoritesRepository: FavoritesRepository
) : ViewModel() {
    private val _isFavorite = MutableStateFlow(false)
    val isFavorite: StateFlow<Boolean> = _isFavorite.asStateFlow()

    private fun checkFavoriteStatus(repositoryId: String) {
        viewModelScope.launch {
            _isFavorite.value = favoritesRepository.isFavorite(repositoryId)
        }
    }

    fun toggleFavorite() {
        val details = _repositoryDetails.value ?: return
        val repository = details.toRepository()
        viewModelScope.launch {
            favoritesRepository.toggleFavorite(repository)
                .onSuccess { isFavorited ->
                    _isFavorite.value = isFavorited
                }
        }
    }
}

// FavoritesViewModel - subscribes to favorites Flow
class FavoritesViewModel(
    private val favoritesRepository: FavoritesRepository
) : ViewModel() {
    private val _favorites = MutableStateFlow<List<Repository>>(emptyList())
    val favorites: StateFlow<List<Repository>> = _favorites.asStateFlow()

    init {
        viewModelScope.launch {
            favoritesRepository.getAllFavorites().collect { favoritesList ->
                _favorites.value = favoritesList
            }
        }
    }

    fun toggleFavorite(repository: Repository) {
        viewModelScope.launch {
            favoritesRepository.toggleFavorite(repository)
        }
    }
}
```

**Why not fetch all favorites in SearchViewModel?**
- More efficient: Only checks favorites for visible/loaded repositories
- Better for large favorite lists: Avoids loading all favorites into memory
- On-demand checking: Favorites checked in background when each page loads
- Immediate UI updates: Map updated synchronously on toggle for responsive feel

### Dependency Injection with Koin

#### Injecting Dependencies in ViewModels

```kotlin
val viewModelModule = module {
    viewModel { SearchViewModel(gitHubRepository = get(), favoritesRepository = get()) }
    viewModel { RepoDetailsViewModel(gitHubRepository = get(), favoritesRepository = get()) }
    viewModel { FavoritesViewModel(favoritesRepository = get()) }
}
```

#### Injecting in Composables

```kotlin
import org.koin.compose.viewmodel.koinViewModel

@Composable
fun SearchScreen(viewModel: SearchViewModel = koinViewModel()) {
    // Use viewModel
}
```

### Adding New GraphQL Queries

1. Create a new `.graphql` file in `composeApp/src/commonMain/graphql/`
2. Write your GraphQL query following existing patterns
3. Build the project: `./gradlew :composeApp:generateApolloSources`
4. Generated query classes will be available in `data.graphql` package
5. Create a wrapper method in `GitHubApiClient` to expose the query

Example:
```graphql
# SearchUsers.graphql
query SearchUsers($query: String!, $first: Int!, $after: String) {
  search(query: $query, type: USER, first: $first, after: $after) {
    edges {
      node {
        ... on User {
          id
          login
          avatarUrl
          bio
        }
      }
    }
  }
}
```

Then in `GitHubApiClient.kt`:
```kotlin
suspend fun searchUsers(query: String, first: Int = 20, after: String? = null): SearchUsersQuery.Data {
    // Implementation similar to searchRepositories
}
```

### Adding New Database Tables

1. Create a new `.sq` file in `composeApp/src/commonMain/sqldelight/`
2. Define your table and queries:
```sql
CREATE TABLE IF NOT EXISTS MyTable (
    id TEXT PRIMARY KEY,
    -- columns...
);

selectAll:
SELECT * FROM MyTable;

-- More queries...
```

3. Build the project: `./gradlew :composeApp:generateCommonMainReposBrowserDatabaseInterface`
4. Create a wrapper class similar to `FavoritesDatabase`
5. Add to Koin module:
```kotlin
val databaseModule = module {
    single { FavoritesDatabase(driver = get()) }
    single { MyTableDatabase(driver = get()) }  // New table
}
```

### Platform Abstractions

Use the `Platform.kt` expect/actual pattern for platform-specific implementations:
- Define `expect` declarations in `commonMain/Platform.kt`
- Provide `actual` implementations in `androidMain/` and `iosMain/`

### Version Catalog

Dependencies are managed via Gradle version catalog in `gradle/libs.versions.toml`. Use `libs.` prefix to reference dependencies (e.g., `libs.apollo.runtime`).

### Compose Resources

Shared resources (images, strings) go in `composeApp/src/commonMain/composeResources/`. Access them via generated `Res` object:
```kotlin
import reposbrowser.composeapp.generated.resources.Res
import reposbrowser.composeapp.generated.resources.compose_multiplatform
```

### Testing

- Common tests: `composeApp/src/commonTest/kotlin/`
- Use `kotlin.test` framework for multiplatform tests
- Run with `./gradlew :composeApp:test` or platform-specific test tasks

## Important Build Artifacts

### Generated Code

The following directories contain auto-generated code and should NOT be edited:

- `composeApp/build/generated/source/apollo/` - Apollo GraphQL generated classes
- `composeApp/build/generated/sqldelight/` - SQLDelight generated database code
- `composeApp/build/generated/compose/` - Compose resource accessors

### File Structure Reference

```
composeApp/src/
├── commonMain/kotlin/com/honcharenko/reposbrowser/
│   ├── config/
│   │   ├── Secrets.kt                    # GitHub token (gitignored)
│   │   └── Secrets.example.kt            # Template
│   ├── data/
│   │   ├── api/
│   │   │   ├── ApolloClientFactory.kt    # Apollo setup
│   │   │   └── GitHubApiClient.kt        # API wrapper
│   │   ├── local/
│   │   │   └── FavoritesDatabase.kt      # SQLDelight wrapper
│   │   ├── model/
│   │   │   ├── Repository.kt            # List model
│   │   │   └── RepositoryDetails.kt     # Detail model
│   │   └── repository/
│   │       ├── GitHubRepository.kt       # API interface
│   │       ├── GitHubRepositoryImpl.kt    # API implementation
│   │       ├── FavoritesRepository.kt    # Local interface
│   │       └── FavoritesRepositoryImpl.kt # Local implementation
│   ├── di/
│   │   ├── KoinInit.kt                  # Main DI setup
│   │   ├── NetworkModule.kt             # API dependencies
│   │   ├── DatabaseModule.kt            # DB dependencies
│   │   ├── RepositoryModule.kt          # Repository setup
│   │   └── ViewModelModule.kt           # ViewModel setup
│   ├── ui/
│   │   ├── screens/
│   │   │   ├── SearchScreen.kt          # Search UI (done)
│   │   │   ├── RepoDetailsScreen.kt     # Details UI (done)
│   │   │   └── FavoritesScreen.kt       # Favorites UI (done)
│   │   ├── components/
│   │   │   ├── RepositoryCard.kt        # Repo card component (done)
│   │   │   ├── LanguageItem.kt          # Language item component (done)
│   │   │   ├── LoadingIndicator.kt      # Loading indicator (done)
│   │   │   ├── ErrorState.kt            # Error state component (done)
│   │   │   └── StatItem.kt              # Statistics item component (done)
│   │   └── theme/
│   │       └── Theme.kt                 # App theme (done)
│   ├── viewmodel/
│   │   ├── SearchViewModel.kt           # Search state with favorites map (done)
│   │   ├── RepoDetailsViewModel.kt      # Details state with favorites (done)
│   │   └── FavoritesViewModel.kt        # Favorites state with Flow (done)
│   ├── util/
│   │   └── DateFormatter.kt             # Date formatting with kotlin.time.Clock (done)
│   └── App.kt                           # Main app composable
│
├── androidMain/kotlin/com/honcharenko/reposbrowser/
│   ├── Navigation.kt                    # Android navigation with details (Phase 4)
│   ├── MainActivity.kt                  # Android entry point
│   ├── Platform.android.kt              # Android platform impl
│   ├── data/local/
│   │   └── DatabaseDriverFactory.android.kt  # Android SQLite driver
│   └── di/
│       └── KoinInit.android.kt          # Android Koin setup
│
└── iosMain/kotlin/com/honcharenko/reposbrowser/
    ├── MainViewController.kt            # iOS view controllers with details (Phase 4)
    ├── Platform.ios.kt                  # iOS platform impl
    ├── data/local/
    │   └── DatabaseDriverFactory.ios.kt # iOS SQLite driver
    └── di/
        └── KoinInit.ios.kt              # iOS Koin setup

iosApp/iosApp/
├── iOSApp.swift                         # iOS app entry point
├── ContentView.swift                    # SwiftUI navigation with details (Phase 4)
└── iosApp.xcodeproj
```

## Common Development Tasks

### Building the Project

```bash
# Debug build
./gradlew :composeApp:assembleDebug

# Release build
./gradlew :composeApp:assembleRelease

# Clean build
./gradlew clean build

# Fast incremental build (during development)
./gradlew :composeApp:assemble
```

### Regenerating Generated Code

```bash
# Apollo GraphQL code
./gradlew :composeApp:generateApolloSources

# SQLDelight code
./gradlew :composeApp:generateCommonMainReposBrowserDatabaseInterface

# Both
./gradlew :composeApp:generateApolloSources :composeApp:generateCommonMainReposBrowserDatabaseInterface
```

### Running Tests

```bash
# All tests
./gradlew :composeApp:test

# Specific test class
./gradlew :composeApp:test --tests com.honcharenko.reposbrowser.data.repository.*
```

### Phase 1: Repository Layer (COMPLETED ✅)
- GitHubRepository with search and detail operations
- FavoritesRepository with CRUD operations
- Result type for error handling

### Phase 2: ViewModel Layer (COMPLETED ✅)
- SearchViewModel with search state, pagination, and favorites map
  - On-demand favorites checking: checks each page of results as loaded
  - Maintains reactive Map<String, Boolean> for favorite status
- RepoDetailsViewModel with detail screen state and favorites
  - Progressive data loading: shows basic info from Repository, fetches RepositoryDetails in background
  - Reactive favorite status with immediate UI updates
- FavoritesViewModel with reactive favorites list
  - Subscribes to Flow from FavoritesRepository for automatic updates
- Shared error handling and loading states

### Phase 3: UI Layer (COMPLETED ✅)
- ✅ SearchScreen composable with search UI and favorites integration
- ✅ RepoDetailsScreen composable with progressive data loading
  - Displays Repository data immediately while fetching full RepositoryDetails
  - Header with avatar, stats, metadata, languages, and action buttons
  - DateFormatter utility using kotlin.time.Clock for cross-platform time
- ✅ FavoritesScreen composable with empty state
  - Lists all favorited repositories using RepositoryCard
  - Empty state: "No favorites yet" with helpful message
- ✅ RepositoryCard component with favorite toggle
- ✅ LanguageItem component for language breakdown with colored dots
- ✅ LoadingIndicator, ErrorState, StatItem components

### Phase 4: Navigation (COMPLETED ✅)
- ✅ Compose Navigation setup for Android with bottom navigation
  - Details route with encoded Repository data (pipe-separated, URL-encoded)
  - Navigation from Search → Details and Favorites → Details
- ✅ SwiftUI TabView integration for iOS
  - iOS-Kotlin lambda bridging: module-level `iosRepositoryClickCallback` variable
  - Separate navigation state per tab (`searchSelectedRepository`, `favoritesSelectedRepository`)
- ✅ Platform-specific navigation patterns implemented
- ✅ FavoritesScreen integrated on both platforms
- ✅ Repository details navigation (Search → Details, Favorites → Details)
- ✅ Repository object passed for immediate display while details load
- ✅ Android: String-based navigation with encoded Repository data
- ✅ iOS: NavigationStack with state-driven navigation per tab

## Implementation Status Summary

### Completed Phases (1-4) ✅
All core features are now implemented and working on both Android and iOS:
- **Phase 1:** Complete data layer with GitHub API and local favorites
- **Phase 2:** All ViewModels with proper state management
- **Phase 3:** All UI screens (Search, Details, Favorites) with Material3 design
- **Phase 4:** Full native navigation on both platforms with details and favorites

### Next Steps

#### Phase 5: Polish and Enhancements (TODO)
- Error handling UI improvements (dialogs, snackbars)
- Pull-to-refresh on search and favorites
- Caching strategy for API responses
- Offline mode support
- Search filters (language, stars, etc.)
- Sorting options in favorites
- Share repository functionality
- Open in browser functionality
- State preservation on process death
- Deep linking support
