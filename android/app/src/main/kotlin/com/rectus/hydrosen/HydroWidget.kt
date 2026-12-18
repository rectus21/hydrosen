package com.rectus.hydrosen

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.BitmapFactory
import android.util.Base64
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.util.Calendar

class SmallWidget : HydroWidget()
class WideWidget : HydroWidget()

open class HydroWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        draw(context, manager, ids, this is WideWidget)
    }

    companion object {
        fun publish(context: Context, payload: Map<*, *>) {
            val data = JSONObject()
            for ((key, value) in payload) {
                data.put(key as String, if (value is ByteArray) Base64.encodeToString(value, Base64.NO_WRAP) else value)
            }
            context.getSharedPreferences("widget", Context.MODE_PRIVATE).edit()
                .putString("snapshot", data.toString()).apply()
            val manager = AppWidgetManager.getInstance(context)
            for (type in listOf(SmallWidget::class.java, WideWidget::class.java)) {
                draw(context, manager, manager.getAppWidgetIds(ComponentName(context, type)), type == WideWidget::class.java)
            }
        }

        private fun draw(context: Context, manager: AppWidgetManager, ids: IntArray, wide: Boolean) {
            if (ids.isEmpty()) return
            val views = RemoteViews(context.packageName, R.layout.hydro_widget)
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            views.setOnClickPendingIntent(R.id.hydro_face, PendingIntent.getActivity(
                context, 0, Intent(context, MainActivity::class.java), flags))
            val raw = context.getSharedPreferences("widget", Context.MODE_PRIVATE).getString("snapshot", null)
            if (raw != null) {
                val data = JSONObject(raw)
                val today = Calendar.getInstance().run {
                    get(Calendar.YEAR)*10000 + (get(Calendar.MONTH)+1)*100 + get(Calendar.DAY_OF_MONTH)
                }
                val fresh = data.optInt("day") == today
                val key = (if (fresh) "" else "empty") + (if (wide) "wide" else "small")
                val bytes = Base64.decode(data.getString(key), Base64.NO_WRAP)
                views.setImageViewBitmap(R.id.hydro_face, BitmapFactory.decodeByteArray(bytes, 0, bytes.size))
                views.setContentDescription(R.id.hydro_face, data.getString(if (fresh) "amount" else "emptyAmount"))
                if (wide) {
                    views.setViewVisibility(R.id.hydro_add, View.VISIBLE)
                    views.setContentDescription(R.id.hydro_add, data.getString("add"))
                    views.setOnClickPendingIntent(R.id.hydro_add, PendingIntent.getActivity(
                        context, 1, Intent(context, WidgetAddActivity::class.java), flags))
                }
            }
            manager.updateAppWidget(ids, views)
        }
    }
}
