package app.vakyanaal.calendar

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.WallpaperManager
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.net.Uri
import android.os.Build
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/** Snapshot the Flutter side writes so background receivers can work alone. */
object DinamState {
    data class Obs(
        val id: String,
        val name: String,
        val tithis: List<Int>,
        val wallpaperUri: String,
        val restoreUri: String,
        val enabled: Boolean,
    )

    data class Snapshot(
        val lat: Double,
        val lon: Double,
        val tithiBasis: String,
        val lang: String,
        val natalMoon: Int,
        val observances: List<Obs>,
        val dailyAlert: Boolean = false,
        val dailyAlertTime: String = "07:00",
        val personalAlerts: Boolean = false,
        val morningAlerts: String = "{}",
        val personalAlertPlan: String = "{}",
        val widgetDays: String = "{}",
    )

    private const val FILE = "vakyanaal_state.json"

    fun defaults() = Snapshot(10.3624, 77.9695, "sunset", "en", -1, emptyList())

    fun read(ctx: Context): Snapshot {
        return try {
            val f = File(ctx.filesDir, FILE)
            if (!f.exists()) return defaults()
            val o = JSONObject(f.readText())
            val obs = ArrayList<Obs>()
            val arr = o.optJSONArray("observances") ?: JSONArray()
            for (i in 0 until arr.length()) {
                val e = arr.getJSONObject(i)
                val t = e.optJSONArray("t") ?: JSONArray()
                val tithis = ArrayList<Int>()
                for (k in 0 until t.length()) tithis.add(t.getInt(k))
                obs.add(
                    Obs(
                        id = e.optString("id"),
                        name = e.optString("n"),
                        tithis = tithis,
                        wallpaperUri = e.optString("w"),
                        restoreUri = e.optString("r"),
                        enabled = e.optBoolean("e", true),
                    )
                )
            }
            Snapshot(
                lat = o.optDouble("lat", 10.3624),
                lon = o.optDouble("lon", 77.9695),
                tithiBasis = o.optString("tithiBasis", "sunset"),
                lang = o.optString("lang", "en"),
                natalMoon = o.optInt("natalMoon", -1),
                observances = obs,
                dailyAlert = o.optBoolean("dailyAlert", false),
                dailyAlertTime = o.optString("dailyAlertTime", "07:00"),
                personalAlerts = o.optBoolean("personalAlerts", false),
                morningAlerts = o.optJSONObject("morningAlerts")?.toString() ?: "{}",
                personalAlertPlan = o.optJSONObject("personalAlertsPlan")?.toString() ?: "{}",
                widgetDays = o.optJSONObject("widgetDays")?.toString() ?: "{}",
            )
        } catch (t: Throwable) {
            defaults()
        }
    }

    fun write(ctx: Context, json: String) {
        try {
            val f = File(ctx.filesDir, FILE)
            val tmp = File(ctx.filesDir, "$FILE.tmp")
            tmp.writeText(json)
            tmp.renameTo(f)
            try {
                CalendarWidgetProvider.updateAll(ctx)
            } catch (_: Throwable) {
            }
        } catch (t: Throwable) {
            Log.e("DinamState", "write failed: ${t.message}")
        }
    }
}

/** Wallpaper swap engine: capture current, apply, restore. */
object WallpaperEngineNative {
    private const val TAG = "DinamWP"
    private const val STATE = "wallpaper.state"
    private const val ORIGINAL = "wallpaper_original.png"

    data class WpState(val manual: Boolean, val at: Long)

    private fun originalFile(ctx: Context) = File(ctx.filesDir, ORIGINAL)
    private fun stateFile(ctx: Context) = File(ctx.filesDir, STATE)

    fun state(ctx: Context): WpState? {
        val f = stateFile(ctx)
        if (!f.exists()) return null
        return try {
            val parts = f.readText().split(",")
            WpState(parts.getOrNull(0).toBoolean(), parts.getOrNull(1)?.toLongOrNull() ?: 0L)
        } catch (t: Throwable) {
            WpState(false, 0L)
        }
    }

    fun isApplied(ctx: Context) = stateFile(ctx).exists()

    private fun writeState(ctx: Context, manual: Boolean) {
        stateFile(ctx).writeText("$manual,${System.currentTimeMillis()}")
    }

    fun captureCurrent(ctx: Context): Boolean {
        if (isApplied(ctx)) return originalFile(ctx).exists()
        return try {
            val wm = WallpaperManager.getInstance(ctx)
            val drawable = wm.drawable ?: run {
                Log.w(TAG, "capture: no drawable (live wallpaper or restricted)")
                return false
            }
            val bmp: Bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
                drawable.bitmap
            } else {
                val w = maxOf(drawable.intrinsicWidth, 1)
                val h = maxOf(drawable.intrinsicHeight, 1)
                val b = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
                val c = Canvas(b)
                drawable.setBounds(0, 0, c.width, c.height)
                drawable.draw(c)
                b
            }
            FileOutputStream(originalFile(ctx)).use { out ->
                bmp.compress(Bitmap.CompressFormat.PNG, 100, out)
            }
            Log.d(TAG, "capture: saved ${originalFile(ctx).length()} bytes")
            true
        } catch (t: Throwable) {
            Log.e(TAG, "capture failed: ${t.message}")
            false
        }
    }

    private fun bitmapOf(ctx: Context, ref: String): Bitmap? {
        if (ref.isBlank()) return null
        return try {
            if (ref.contains("://")) {
                ctx.contentResolver.openInputStream(Uri.parse(ref))?.use { BitmapFactory.decodeStream(it) }
            } else {
                BitmapFactory.decodeFile(ref)
            }
        } catch (t: Throwable) {
            Log.e(TAG, "decode failed for $ref: ${t.message}")
            null
        }
    }

    fun apply(ctx: Context, ref: String, manual: Boolean): String {
        val bmp = bitmapOf(ctx, ref) ?: return "Could not open the chosen image"
        return try {
            WallpaperManager.getInstance(ctx).setBitmap(bmp)
            writeState(ctx, manual)
            Log.d(TAG, "apply ok, ${bmp.width}x${bmp.height}")
            "Wallpaper applied"
        } catch (t: Throwable) {
            Log.e(TAG, "apply failed: ${t.message}")
            "Failed: ${t.message}"
        }
    }

    fun restore(ctx: Context, fallback: String): String {
        val fromOriginal = originalFile(ctx).exists()
        val bmp = if (fromOriginal) BitmapFactory.decodeFile(originalFile(ctx).absolutePath) else bitmapOf(ctx, fallback)
        if (bmp == null) {
            stateFile(ctx).delete()
            return if (fromOriginal) "Saved wallpaper is unreadable" else "No saved wallpaper to restore"
        }
        return try {
            WallpaperManager.getInstance(ctx).setBitmap(bmp)
            stateFile(ctx).delete()
            originalFile(ctx).delete()
            Log.d(TAG, "restore ok (fromOriginal=$fromOriginal)")
            "Wallpaper restored"
        } catch (t: Throwable) {
            Log.e(TAG, "restore failed: ${t.message}")
            "Restore failed: ${t.message}"
        }
    }
}

/** Daily 00:10 wallpaper evaluation and the 08:00 Chandra Ashtamam alert. */
object SchedulerNative {
    private const val REQ = 7101
    private const val ALERT_REQ = 7114

    private fun pi(ctx: Context, req: Int, cls: Class<*>): PendingIntent {
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        return PendingIntent.getBroadcast(ctx, req, Intent(ctx, cls), flags)
    }

    fun schedule(ctx: Context) {
        try {
            val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val cal = Calendar.getInstance()
            cal.add(Calendar.DAY_OF_MONTH, 1)
            cal.set(Calendar.HOUR_OF_DAY, 0)
            cal.set(Calendar.MINUTE, 10)
            cal.set(Calendar.SECOND, 0)
            am.setInexactRepeating(
                AlarmManager.RTC_WAKEUP, cal.timeInMillis, 86400000L,
                pi(ctx, REQ, DailyReceiver::class.java)
            )
        } catch (t: Throwable) {
            Log.e("DinamSched", "schedule failed: ${t.message}")
        }
    }

    fun scheduleAlerts(ctx: Context) {
        try {
            val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val cal = Calendar.getInstance()
            cal.set(Calendar.HOUR_OF_DAY, 8)
            cal.set(Calendar.MINUTE, 0)
            cal.set(Calendar.SECOND, 0)
            if (cal.timeInMillis <= System.currentTimeMillis()) cal.add(Calendar.DAY_OF_MONTH, 1)
            am.setInexactRepeating(
                AlarmManager.RTC_WAKEUP, cal.timeInMillis, 86400000L,
                pi(ctx, ALERT_REQ, ChandraAlertReceiver::class.java)
            )
        } catch (t: Throwable) {
            Log.e("DinamSched", "alert schedule failed: ${t.message}")
        }
    }

    fun evaluate(ctx: Context) {
        TithiNative.load(ctx)
        val state = DinamState.read(ctx)
        val basis = state.tithiBasis
        val now = System.currentTimeMillis()
        val today = if (basis == "sunrise") {
            TithiNative.tithiAtSunriseToday(state.lat, state.lon, now)
        } else {
            TithiNative.tithiAtSunsetToday(state.lat, state.lon, now)
        }
        val match = state.observances.firstOrNull { it.enabled && it.wallpaperUri.isNotEmpty() && it.tithis.contains(today) }
        val wp = WallpaperEngineNative.state(ctx)
        if (match != null) {
            if (!WallpaperEngineNative.isApplied(ctx)) {
                WallpaperEngineNative.captureCurrent(ctx)
                WallpaperEngineNative.apply(ctx, match.wallpaperUri, false)
            }
        } else if (wp != null && !wp.manual) {
            WallpaperEngineNative.restore(ctx, "")
        }
    }

    /** Schedules or clears the optional morning panchangam alert. */
    fun scheduleMorning(ctx: Context) {
        try {
            val state = DinamState.read(ctx)
            val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = pi(ctx, 7121, MorningAlertReceiver::class.java)
            am.cancel(pending)
            if (!state.dailyAlert) return
            val hm = state.dailyAlertTime.split(":")
            val hour = hm.getOrNull(0)?.toIntOrNull()?.coerceIn(0, 23) ?: 7
            val minute = hm.getOrNull(1)?.toIntOrNull()?.coerceIn(0, 59) ?: 0
            val cal = Calendar.getInstance()
            cal.set(Calendar.HOUR_OF_DAY, hour)
            cal.set(Calendar.MINUTE, minute)
            cal.set(Calendar.SECOND, 0)
            if (cal.timeInMillis <= System.currentTimeMillis()) cal.add(Calendar.DAY_OF_MONTH, 1)
            am.setInexactRepeating(
                AlarmManager.RTC_WAKEUP, cal.timeInMillis, 86400000L, pending
            )
        } catch (t: Throwable) {
            Log.e("DinamSched", "morning alert schedule failed: ${t.message}")
        }
    }

    /** Schedules or clears the optional personal transit alert (08:05). */
    fun schedulePersonal(ctx: Context) {
        try {
            val state = DinamState.read(ctx)
            val am = ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pending = pi(ctx, 7122, PersonalAlertReceiver::class.java)
            am.cancel(pending)
            if (!state.personalAlerts) return
            val cal = Calendar.getInstance()
            cal.set(Calendar.HOUR_OF_DAY, 8)
            cal.set(Calendar.MINUTE, 5)
            cal.set(Calendar.SECOND, 0)
            if (cal.timeInMillis <= System.currentTimeMillis()) cal.add(Calendar.DAY_OF_MONTH, 1)
            am.setInexactRepeating(
                AlarmManager.RTC_WAKEUP, cal.timeInMillis, 86400000L, pending
            )
        } catch (t: Throwable) {
            Log.e("DinamSched", "personal alert schedule failed: ${t.message}")
        }
    }
}

object ChandraAlertsNative {
    private const val CHANNEL = "chandra_ashtamam"
    private const val NOTIFY_ID = 7201
    private val IST: TimeZone = TimeZone.getTimeZone("GMT+05:30")

    private val monthsTa = arrayOf(
        "ஜன", "பிப்", "மார்", "ஏப்", "மே", "ஜூன்",
        "ஜூலை", "ஆக", "செப்", "அக்", "நவ", "டிச",
    )
    private val signsTa = arrayOf(
        "மேஷம்", "ரிஷபம்", "மிதுனம்", "கடகம்", "சிம்மம்", "கன்னி",
        "துலாம்", "விருச்சிகம்", "தனுசு", "மகரம்", "கும்பம்", "மீனம்",
    )

    fun ensureChannel(ctx: Context, ta: Boolean = false) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val old = nm.getNotificationChannel(CHANNEL)
        val wantName = if (ta) "சந்திர அஷ்டமம்" else "Chandra Ashtamam"
        if (old != null && old.name == wantName) return
        val ch = NotificationChannel(CHANNEL, wantName, NotificationManager.IMPORTANCE_HIGH)
        ch.description = if (ta) {
            "சந்திரன் உங்கள் சந்திரனிலிருந்து 8-ம் இடத்திற்கு வரும் முந்தைய நாளும் அன்றைய நாளும் நினைவூட்டும்."
        } else {
            "Reminds you the day before and on the day the Moon sits in the 8th from your Chandra."
        }
        nm.createNotificationChannel(ch)
    }

    private fun dayStart(ms: Long): Long = TithiNative.dayStart(ms)

    private fun dayMon(ms: Long, ta: Boolean): String {
        val c = Calendar.getInstance(IST).apply { timeInMillis = ms }
        return if (ta) {
            "${c.get(Calendar.DAY_OF_MONTH)} ${monthsTa[c.get(Calendar.MONTH)]}"
        } else {
            SimpleDateFormat("d MMM", Locale.ENGLISH).apply { timeZone = IST }.format(Date(ms))
        }
    }

    private fun endText(endMs: Long, todayStart: Long, ta: Boolean): String {
        val tf = SimpleDateFormat("HH:mm", Locale.ENGLISH).apply { timeZone = IST }
        return if (dayStart(endMs) == todayStart) {
            if (ta) "${tf.format(Date(endMs))} இன்று" else "${tf.format(Date(endMs))} today"
        } else {
            "${dayMon(endMs, ta)} ${tf.format(Date(endMs))}"
        }
    }

    /** `(title, body)` or null. */
    fun message(ctx: Context, nowMs: Long): Pair<String, String>? {
        val snap = DinamState.read(ctx)
        val natal = snap.natalMoon
        if (natal < 0) return null
        val ta = snap.lang == "ta"
        val eighth = (natal + 7) % 12
        val windows = TithiNative.transitWindows(eighth, nowMs - 172800000L, 4)
        if (windows.isEmpty()) return null
        val today = dayStart(nowMs)
        val tomorrow = today + 86400000L
        val sign = if (ta) signsTa[eighth] else TithiNative.signs[eighth]
        val tf = SimpleDateFormat("HH:mm", Locale.ENGLISH).apply { timeZone = IST }
        val titleToday = if (ta) "சந்திர அஷ்டமம் இன்று" else "Chandra Ashtamam today"
        val titleTomorrow = if (ta) "சந்திர அஷ்டமம் நாளை" else "Chandra Ashtamam tomorrow"
        val live = windows.firstOrNull { nowMs >= it.first && nowMs < it.second }
        val next = windows.firstOrNull { it.first > nowMs }
        if (live != null) {
            val startedToday = dayStart(live.first) == today
            val until = endText(live.second, today, ta)
            return if (startedToday) {
                val t = tf.format(Date(live.first))
                Pair(
                    titleToday,
                    if (ta) {
                        "சந்திரன் உங்கள் சந்திரனிலிருந்து 8-ம் இடமான $sign-க்கு இன்று $t மணிக்கு நுழைகிறது; $until வரை."
                    } else {
                        "The Moon enters $sign, the 8th from your Chandra, at $t today, until $until."
                    }
                )
            } else {
                Pair(
                    titleToday,
                    if (ta) {
                        "சந்திரன் உங்கள் சந்திரனிலிருந்து 8-ம் இடமான $sign-ல் உள்ளது; $until வரை."
                    } else {
                        "The Moon is in $sign, the 8th from your Chandra, until $until."
                    }
                )
            }
        }
        if (next == null) return null
        val startDay = dayStart(next.first)
        val whenText = tf.format(Date(next.first))
        val until2 = endText(next.second, today, ta)
        if (startDay == today) {
            return Pair(
                titleToday,
                if (ta) {
                    "சந்திரன் உங்கள் சந்திரனிலிருந்து 8-ம் இடமான $sign-க்கு இன்று $whenText மணிக்கு நுழைகிறது; $until2 வரை."
                } else {
                    "The Moon enters $sign, the 8th from your Chandra, at $whenText today, until $until2."
                }
            )
        }
        if (startDay != tomorrow) return null
        return Pair(
            titleTomorrow,
            if (ta) {
                "சந்திரன் உங்கள் சந்திரனிலிருந்து 8-ம் இடமான $sign-க்கு நாளை (${dayMon(next.first, true)}) $whenText மணிக்கு நுழைகிறது; $until2 வரை."
            } else {
                "The Moon enters $sign, the 8th from your Chandra, tomorrow (${dayMon(next.first, false)}) at $whenText, until $until2."
            }
        )
    }

    fun checkAndNotify(ctx: Context) {
        try {
            if (Build.VERSION.SDK_INT >= 33 &&
                ctx.checkSelfPermission(android.Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED
            ) return
            TithiNative.load(ctx)
            val now = System.currentTimeMillis()
            val prefs = ctx.getSharedPreferences("vakyanaal", Context.MODE_PRIVATE)
            val today = dayStart(now)
            val msg = message(ctx, now)
            val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (msg == null) {
                if (prefs.getLong("chandraAlertDay", 0L) != today) {
                    nm.cancel(NOTIFY_ID)
                    prefs.edit().putLong("chandraAlertDay", 0L).apply()
                }
                return
            }
            ensureChannel(ctx, DinamState.read(ctx).lang == "ta")
            val open = PendingIntent.getActivity(
                ctx, 0, Intent(ctx, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val n = Notification.Builder(ctx, CHANNEL)
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle(msg.first)
                .setContentText(msg.second)
                .setStyle(Notification.BigTextStyle().bigText(msg.second))
                .setContentIntent(open)
                .setAutoCancel(true)
                .build()
            nm.notify(NOTIFY_ID, n)
            prefs.edit().putLong("chandraAlertDay", today).apply()
        } catch (t: Throwable) {
            Log.e("DinamAlert", "checkAndNotify failed: ${t.message}")
        }
    }
}
