package com.gigsplit.gigsplit

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.widget.RemoteViews

class EarningsWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val earnings    = prefs.getString("flutter.earnings_month",       "£0") ?: "£0"
        val outstanding = prefs.getString("flutter.earnings_outstanding", "£0") ?: "£0"

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.earnings_widget)
            views.setTextViewText(R.id.widget_earnings,    earnings)
            views.setTextViewText(R.id.widget_outstanding, outstanding)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
