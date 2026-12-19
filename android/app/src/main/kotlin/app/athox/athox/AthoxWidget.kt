package app.athox.athox

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class AthoxWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.athox_widget)
            widgetData.getString("character", null)?.let { path ->
                BitmapFactory.decodeFile(path)?.let {
                    views.setImageViewBitmap(R.id.widget_character, it)
                }
            }
            views.setTextViewText(R.id.widget_stage, widgetData.getString("stage", "athox"))
            views.setTextViewText(R.id.widget_left, widgetData.getString("left", ""))
            views.setOnClickPendingIntent(
                R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
