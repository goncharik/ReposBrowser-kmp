package com.honcharenko.reposbrowser.util

import kotlin.time.Clock
import kotlin.time.Duration.Companion.days
import kotlin.time.Duration.Companion.hours
import kotlin.time.Duration.Companion.minutes
import kotlin.time.Instant
import kotlinx.datetime.Month
import kotlinx.datetime.TimeZone
import kotlinx.datetime.toLocalDateTime

/** Utility object for formatting dates in various formats. */
@OptIn(kotlin.time.ExperimentalTime::class)
object DateFormatter {

    /**
     * Formats an ISO 8601 date string to a formatted date like "Jan 15, 2023" Example:
     * "2023-01-15T10:30:00Z" -> "Jan 15, 2023"
     */
    fun formatCreatedDate(isoString: String): String {
        return try {
            val instant = Instant.parse(isoString)
            val localDate = instant.toLocalDateTime(TimeZone.UTC)
            val monthName = getMonthName(localDate.month)
            "$monthName ${localDate.day}, ${localDate.year}"
        } catch (e: Exception) {
            "Unknown date"
        }
    }

    /**
     * Formats an ISO 8601 date string to relative time like "2 months ago" Example:
     * "2024-10-15T10:30:00Z" -> "3 weeks ago"
     */
    fun formatRelativeTime(isoString: String): String {
        return try {
            val then = Instant.parse(isoString)
            val now = Clock.System.now()
            val duration = now - then

            when {
                duration >= 365.days -> {
                    val years = duration.inWholeDays / 365
                    "$years ${if (years == 1L) "year" else "years"} ago"
                }
                duration >= 30.days -> {
                    val months = duration.inWholeDays / 30
                    "$months ${if (months == 1L) "month" else "months"} ago"
                }
                duration >= 7.days -> {
                    val weeks = duration.inWholeDays / 7
                    "$weeks ${if (weeks == 1L) "week" else "weeks"} ago"
                }
                duration >= 1.days -> {
                    val days = duration.inWholeDays
                    "$days ${if (days == 1L) "day" else "days"} ago"
                }
                duration >= 1.hours -> {
                    val hours = duration.inWholeHours
                    "$hours ${if (hours == 1L) "hour" else "hours"} ago"
                }
                duration >= 1.minutes -> {
                    val minutes = duration.inWholeMinutes
                    "$minutes ${if (minutes == 1L) "minute" else "minutes"} ago"
                }
                else -> "just now"
            }
        } catch (e: Exception) {
            "recently"
        }
    }

    /** Converts month to abbreviated month name */
    private fun getMonthName(month: Month): String {
        return when (month) {
            Month.JANUARY -> "Jan"
            Month.FEBRUARY -> "Feb"
            Month.MARCH -> "Mar"
            Month.APRIL -> "Apr"
            Month.MAY -> "May"
            Month.JUNE -> "Jun"
            Month.JULY -> "Jul"
            Month.AUGUST -> "Aug"
            Month.SEPTEMBER -> "Sep"
            Month.OCTOBER -> "Oct"
            Month.NOVEMBER -> "Nov"
            Month.DECEMBER -> "Dec"
        }
    }
}
