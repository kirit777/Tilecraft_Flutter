package com.tilecraft.tilecraft

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

abstract class TilecraftBaseWidgetProvider(
    private val imageKey: String,
    private val defaultTitle: String,
    private val sizeBadge: String
) : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.tilecraft_widget_layout)

            val pendingIntent = HomeWidgetLaunchIntent.getActivity(
                context,
                MainActivity::class.java
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            val imagePath = widgetData.getString(imageKey, null)
            val savedTitle = widgetData.getString("${imageKey}_title", defaultTitle) ?: defaultTitle

            if (!imagePath.isNullOrEmpty() && File(imagePath).exists()) {
                val bitmap = BitmapFactory.decodeFile(imagePath)
                if (bitmap != null) {
                    views.setImageViewBitmap(R.id.widget_image, bitmap)
                    views.setViewVisibility(R.id.widget_image, View.VISIBLE)
                    views.setViewVisibility(R.id.widget_fallback, View.GONE)
                } else {
                    showFallback(views, savedTitle)
                }
            } else {
                showFallback(views, savedTitle)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }

    private fun showFallback(views: RemoteViews, title: String) {
        views.setViewVisibility(R.id.widget_image, View.GONE)
        views.setViewVisibility(R.id.widget_fallback, View.VISIBLE)
        views.setTextViewText(R.id.widget_badge, "TILECRAFT · $sizeBadge")
        views.setTextViewText(R.id.widget_title, title)
    }
}

class TilecraftSmallWidgetProvider :
    TilecraftBaseWidgetProvider("tilecraft_small_img", "Swiss Dial", "2×2")

class TilecraftMediumWidgetProvider :
    TilecraftBaseWidgetProvider("tilecraft_medium_img", "Minimal Flip Clock", "4×2")

class TilecraftLargeWidgetProvider :
    TilecraftBaseWidgetProvider("tilecraft_large_img", "Global Studio Board", "4×4")
