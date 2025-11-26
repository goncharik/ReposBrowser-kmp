package com.honcharenko.reposbrowser.di

import com.honcharenko.reposbrowser.viewmodel.FavoritesViewModel
import com.honcharenko.reposbrowser.viewmodel.SearchViewModel
import org.koin.core.component.KoinComponent
import org.koin.core.component.inject

/**
 * Helper object to access Koin dependencies from Swift.
 * Provides easy access to ViewModels for iOS.
 */
object KoinHelper : KoinComponent {
    fun getSearchViewModel(): SearchViewModel {
        val viewModel: SearchViewModel by inject()
        return viewModel
    }

    fun getFavoritesViewModel(): FavoritesViewModel {
        val viewModel: FavoritesViewModel by inject()
        return viewModel
    }
}
