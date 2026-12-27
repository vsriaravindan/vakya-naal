package app.vakyanaal.calendar

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/** Morning panchangam and personal transit notifications, fully precomputed
 * by the Dart engine for the next weeks (with a native fallback). */
object DailyAlertsNative {
    private const val MORNING_CHANNEL = "daily_panchangam"
    private const val PERSONAL_CHANNEL = "personal_alerts"
    private const val ID_MORNING = 7301
    private const val ID_PERSONAL = 7302
    private val IST: TimeZone = TimeZone.getTimeZone("GMT+05:30")

    data class Msg(val title: String, val body: String)

    private fun dateKey(nowMs: Long): String {
        val c = Calendar.getInstance(IST).apply { timeInMillis = nowMs }
        return String.format(
            Locale.US, "%04d-%02d-%02d",
            c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH)
        )
    }

    fun lookup(mapJson: String, key: String): Msg? {
        return try {
            val o = org.json.JSONObject(mapJson).optJSONObject(key) ?: return null
            val t = o.optString("t")
            val b = o.optString("b")
            if (t.isEmpty() && b.isEmpty()) null else Msg(t, b)
        } catch (_: Throwable) {
            null
        }
    }

    private fun ensureChannel(ctx: Context, id: String, name: String, desc: String) {
        if (Build.VERSION.SDK_INT < 26) return
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (nm.getNotificationChannel(id) != null) return
        val ch = NotificationChannel(id, name, NotificationManager.IMPORTANCE_DEFAULT)
        ch.description = desc
        nm.createNotificationChannel(ch)
    }

    private fun show(ctx: Context, channel: String, channelName: String, channelDesc: String, id: Int, msg: Msg) {
        try {
            if (Build.VERSION.SDK_INT >= 33 &&
                ctx.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) !=
                android.content.pm.PackageManager.PERMISSION_GRANTED
            ) return
            ensureChannel(ctx, channel, channelName, channelDesc)
            val open = PendingIntent.getActivity(
                ctx, id, Intent(ctx, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val n = Notification.Builder(ctx, channel)
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(msg.title)
                .setContentText(msg.body.lines().firstOrNull() ?: msg.body)
                .setStyle(Notification.BigTextStyle().bigText(msg.body))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build()
            (ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).notify(id, n)
        } catch (t: Throwable) {
            Log.e("DinamAlert", "show failed: ${t.message}")
        }
    }

    fun notifyMorning(ctx: Context) {
        try {
            val snap = DinamState.read(ctx)
            if (!snap.dailyAlert) return
            val now = System.currentTimeMillis()
            var msg = lookup(snap.morningAlerts, dateKey(now))
            if (msg == null) {
                TithiNative.load(ctx)
                val basis = snap.tithiBasis
                val tithi = if (basis == "sunrise") {
                    TithiNative.tithiAtSunriseToday(snap.lat, snap.lon, now)
                } else {
                    TithiNative.tithiAtSunsetToday(snap.lat, snap.lon, now)
                }
                val ta = snap.lang == "ta"
                val sunrise = TithiNative.sunriseFor(now, snap.lat, snap.lon)
                val sunset = TithiNative.sunsetFor(now, snap.lat, snap.lon)
                val tf = java.text.SimpleDateFormat("HH:mm", Locale.ENGLISH).apply { timeZone = IST }
                val rise = tf.format(java.util.Date(sunrise))
                val set = tf.format(java.util.Date(sunset))
                val body = if (ta) {
                    "திதி: ${TithiNative.tithiName(tithi, true)}\nசூரிய உதயம் $rise · அஸ்தமனம் $set"
                } else {
                    "Tithi: ${TithiNative.tithiName(tithi, false)}\nSunrise $rise · Sunset $set"
                }
                msg = Msg(if (ta) "இன்றைய பஞ்சாங்கம்" else "Today's panchangam", body)
            }
            val ta = snap.lang == "ta"
            show(
                ctx, MORNING_CHANNEL,
                if (ta) "இன்றைய பஞ்சாங்கம்" else "Morning panchangam",
                if (ta) "தினசரி காலை பஞ்சாங்க அறிவிப்பு" else "Daily morning panchangam alert",
                ID_MORNING, msg
            )
        } catch (t: Throwable) {
            Log.e("DinamAlert", "notifyMorning failed: ${t.message}")
        }
    }

    fun notifyPersonal(ctx: Context) {
        try {
            val snap = DinamState.read(ctx)
            if (!snap.personalAlerts) return
            val msg = lookup(snap.personalAlertPlan, dateKey(System.currentTimeMillis())) ?: return
            val ta = snap.lang == "ta"
            show(
                ctx, PERSONAL_CHANNEL,
                if (ta) "உங்கள் நாள்" else "Your day",
                if (ta) "தசை, சாடே சாதி, பெயர்ச்சி, ஜென்ம நட்சத்திர எச்சரிக்கைகள்" else "Dasha, Sade Sati, peyarchi and janma nakshatra alerts",
                ID_PERSONAL, msg
            )
        } catch (t: Throwable) {
            Log.e("DinamAlert", "notifyPersonal failed: ${t.message}")
        }
    }
}

/** Home-screen widget: today's tithi, nakshatra/marks, sunrise/sunset,
 * Rahu kalam and first good window from the Dart-precomputed 45-day plan. */
class CalendarWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(ctx: Context, mgr: AppWidgetManager, ids: IntArray) {
        for (id in ids) updateOne(ctx, mgr, id)
    }

    companion object {
        private val IST: TimeZone = TimeZone.getTimeZone("GMT+05:30")

        fun updateAll(ctx: Context) {
            try {
                val mgr = AppWidgetManager.getInstance(ctx)
                val ids = mgr.getAppWidgetIds(ComponentName(ctx, CalendarWidgetProvider::class.java))
                for (id in ids) updateOne(ctx, mgr, id)
            } catch (_: Throwable) {
            }
        }

        private fun dateKey(nowMs: Long): String {
            val c = Calendar.getInstance(IST).apply { timeInMillis = nowMs }
            return String.format(
                Locale.US, "%04d-%02d-%02d",
                c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH)
            )
        }

        private fun updateOne(ctx: Context, mgr: AppWidgetManager, id: Int) {
            try {
                val snap = DinamState.read(ctx)
                val now = System.currentTimeMillis()
                val ta = snap.lang == "ta"
                var title = if (ta) "நாள்" else "Naal"
                var tithi = ""
                var sub = ""
                var sun = ""
                var kalam = ""
                var good = ""
                var found = false
                try {
                    val days = org.json.JSONObject(snap.widgetDays)
                    val o = days.optJSONObject(dateKey(now))
                    if (o != null) {
                        title = o.optString("title", title)
                        tithi = o.optString("tithi")
                        sub = o.optString("sub")
                        sun = o.optString("sun")
                        kalam = o.optString("kalam")
                        good = o.optString("good")
                        found = tithi.isNotEmpty()
                    }
                } catch (_: Throwable) {
                }
                if (!found) {
                    TithiNative.load(ctx)
                    val t = if (snap.tithiBasis == "sunrise") {
                        TithiNative.tithiAtSunriseToday(snap.lat, snap.lon, now)
                    } else {
                        TithiNative.tithiAtSunsetToday(snap.lat, snap.lon, now)
                    }
                    tithi = TithiNative.tithiName(t, ta)
                    val tf = java.text.SimpleDateFormat("HH:mm", Locale.ENGLISH).apply { timeZone = IST }
                    val rise = tf.format(java.util.Date(TithiNative.sunriseFor(now, snap.lat, snap.lon)))
                    val set = tf.format(java.util.Date(TithiNative.sunsetFor(now, snap.lat, snap.lon)))
                    sun = if (ta) "உதயம் $rise · அஸ்தமனம் $set" else "Sunrise $rise · Sunset $set"
                }
                val views = RemoteViews(ctx.packageName, R.layout.widget_panchangam)
                views.setTextViewText(R.id.widget_title, title)
                views.setTextViewText(R.id.widget_tithi, tithi)
                views.setTextViewText(R.id.widget_sub, sub)
                views.setTextViewText(R.id.widget_sun, sun)
                views.setTextViewText(R.id.widget_kalam, kalam)
                views.setTextViewText(R.id.widget_good, good)
                val open = PendingIntent.getActivity(
                    ctx, 7401, Intent(ctx, MainActivity::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_title, open)
                views.setOnClickPendingIntent(R.id.widget_tithi, open)
                views.setOnClickPendingIntent(R.id.widget_root, open)
                mgr.updateAppWidget(id, views)
            } catch (t: Throwable) {
                Log.e("DinamWidget", "update failed: ${t.message}")
            }
        }
    }
}
