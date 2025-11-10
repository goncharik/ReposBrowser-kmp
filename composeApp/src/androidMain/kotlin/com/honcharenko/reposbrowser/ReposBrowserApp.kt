package com.honcharenko.reposbrowser

import android.app.Application
import com.honcharenko.reposbrowser.di.initKoin
import org.koin.android.ext.koin.androidContext
import org.koin.android.ext.koin.androidLogger
import org.koin.core.logger.Level

/** Application class for the Android app. Initializes Koin DI. */
class ReposBrowserApp : Application() {

    override fun onCreate() {
        super.onCreate()

        // Initialize Koin for Android
        initKoin {
            androidLogger(Level.ERROR) // Only log errors in production
            androidContext(this@ReposBrowserApp)
        }
    }
}
