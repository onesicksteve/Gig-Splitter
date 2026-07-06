package com.gigsplit.gigsplit

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

class NextGigWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val venue = prefs.getString("flutter.next_gig_venue", "No gigs booked") ?: "No gigs booked"
        val date  = prefs.getString("flutter.next_gig_date",  "") ?: ""
        val days  = prefs.getString("flutter.next_gig_days",  "") ?: ""

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.next_gig_widget)
            views.setTextViewText(R.id.widget_venue, venue)
            views.setTextViewText(R.id.widget_date,  date)
            views.setTextViewText(R.id.widget_days,  days)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
