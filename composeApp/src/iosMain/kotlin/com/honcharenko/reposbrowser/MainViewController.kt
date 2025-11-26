package com.honcharenko.reposbrowser

import androidx.compose.ui.window.ComposeUIViewController
import com.honcharenko.reposbrowser.data.model.Repository
import com.honcharenko.reposbrowser.di.initKoin
import com.honcharenko.reposbrowser.ui.screens.RepoDetailsScreen
import com.honcharenko.reposbrowser.ui.theme.AppTheme

/**
 * Initializes Koin for iOS. Should be called once from Swift/UIKit before using the
 * MainViewController.
 */
fun initKoinIos() {
    initKoin()
}

/**
 * Repository details screen view controller for iOS. Used for drill-down navigation from search
 * and favorites screens.
 *
 * RepoDetailsScreen remains in Compose Multiplatform while SearchScreen and FavoritesScreen
 * are now native SwiftUI.
 *
 * @param repository Repository object to display details for
 */
fun RepoDetailsViewController(repository: Repository) = ComposeUIViewController {
    AppTheme {
        RepoDetailsScreen(
                repository = repository,
                onNavigateBack = { /* SwiftUI handles back navigation */}
        )
    }
}
