package app.athox.athox

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class AthoxWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.athox_widget)
            widgetData.getString("character", null)?.let { path ->
                BitmapFactory.decodeFile(path)?.let {
                    views.setImageViewBitmap(R.id.widget_character, it)
                }
            }
            views.setTextViewText(R.id.widget_stage, widgetData.getString("stage", "athox"))
            views.setTextViewText(R.id.widget_left, if (widgetData.getString("day", "") == today) widgetData.getString("left", "") else "Tus misiones te esperan")
            views.setOnClickPendingIntent(
                R.id.widget_root,
                HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
