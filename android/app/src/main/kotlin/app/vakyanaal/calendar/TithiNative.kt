package app.vakyanaal.calendar

import android.content.Context
import org.json.JSONObject
import java.util.Calendar
import java.util.TimeZone
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.roundToLong
import kotlin.math.sin
import kotlin.math.tan

/**
 * Minimal port of the ephemeris lookups the background receivers need:
 * tithi at sunrise/sunset (for the daily wallpaper swap) and Moon-sign
 * windows (for the Chandra Ashtamam alert). Tables are the same JSON assets
 * the Flutter UI reads.
 */
object TithiNative {
    const val IST_OFFSET_MS = 19800000L
    private const val UJJAIN_LON = 75.7885
    private const val KALI_EPOCH_JDN = 588466.0
    private const val ARC360 = 21600.0
    private val BHUPA = doubleArrayOf(
        0.0, 14.0, 32.0, 54.0, 78.0, 105.0, 133.0, 163.0, 194.0, 224.0, 254.0, 284.0, 311.0, 335.0,
        358.0, 376.0, 391.0, 403.0, 411.0, 415.0, 416.0, 412.0, 406.0, 398.0, 386.0, 374.0, 361.0,
        347.0, 334.0, 322.0, 311.0, 303.0, 297.0, 295.0, 296.0, 301.0, 309.0, 322.0,
    )
    private val BHUJANTARA = doubleArrayOf(16.0, 7.0, -5.0, -15.0, -21.0, -21.0, -14.0, -6.0, 4.0, 14.0, 20.0, 21.0)
    private val CARA_PER_SHADOW = doubleArrayOf(20.0, 16.0, 20.0 / 3.0)
    private const val BASE_MS = -631152000000L // 1950-01-01T00:00:00Z
    private const val BASE_MIN = BASE_MS / 60000L

    private val tithiNamesEn = arrayOf(
        "Pratipada", "Dwitiya", "Tritiya", "Chaturthi", "Panchami", "Shashthi", "Saptami",
        "Ashtami", "Navami", "Dasami", "Ekadasi", "Dwadasi", "Trayodasi", "Chaturdasi", "Pournami",
        "Pratipada", "Dwitiya", "Tritiya", "Chaturthi", "Panchami", "Shashthi", "Saptami",
        "Ashtami", "Navami", "Dasami", "Ekadasi", "Dwadasi", "Trayodasi", "Chaturdasi", "Amavasya",
    )
    private val tithiNamesTa = arrayOf(
        "பிரதமை", "துவிதியை", "திருதியை", "சதுர்த்தி", "பஞ்சமி", "சஷ்டி", "சப்தமி",
        "அஷ்டமி", "நவமி", "தசமி", "ஏகாதசி", "துவாதசி", "திரயோதசி", "சதுர்தசி", "பௌர்ணமி",
        "பிரதமை", "துவிதியை", "திருதியை", "சதுர்த்தி", "பஞ்சமி", "சஷ்டி", "சப்தமி",
        "அஷ்டமி", "நவமி", "தசமி", "ஏகாதசி", "துவாதசி", "திரயோதசி", "சதுர்தசி", "அமாவாசை",
    )

    val signs = arrayOf(
        "Mesham", "Rishabam", "Mithunam", "Kadagam", "Simmam", "Kanni",
        "Thulaam", "Vrichigam", "Dhanusu", "Makaram", "Kumbam", "Meenam",
    )

    private val istZone: TimeZone = TimeZone.getTimeZone("GMT+05:30")

    private var loaded = false
    private var tN = IntArray(0)
    private var tStart = IntArray(0)
    private var mSign = IntArray(0)
    private var mStart = IntArray(0)

    @Synchronized
    fun load(ctx: Context) {
        if (loaded) return
        runCatching {
            val tr = rows(ctx.assets.open("tithi.json").bufferedReader().use { it.readText() })
            tN = tr.first
            tStart = tr.second
            val mr = rows(ctx.assets.open("moon.json").bufferedReader().use { it.readText() })
            mSign = mr.first
            mStart = mr.second
            loaded = tN.isNotEmpty() && mSign.isNotEmpty()
        }
    }

    private fun rows(raw: String): Pair<IntArray, IntArray> {
        val arr = JSONObject(raw).getJSONArray("rows")
        val sign = IntArray(arr.length())
        val start = IntArray(arr.length())
        for (i in 0 until arr.length()) {
            val r = arr.getJSONArray(i)
            sign[i] = r.getInt(0)
            start[i] = r.getInt(1)
        }
        return Pair(sign, start)
    }

    private fun minutes(ms: Long): Int = ((ms - BASE_MS) / 60000L).toInt()

    private fun indexAt(min: Int, starts: IntArray): Int {
        var lo = 0
        var hi = starts.size - 1
        var ans = 0
        while (lo <= hi) {
            val mid = (lo + hi) ushr 1
            if (starts[mid] <= min) {
                ans = mid
                lo = mid + 1
            } else {
                hi = mid - 1
            }
        }
        return ans
    }

    fun at(ms: Long): IntArray {
        val m = minutes(ms)
        val i = indexAt(m, tStart)
        val start = BASE_MIN.toInt() + tStart[i]
        val end = if (i + 1 < tStart.size) BASE_MIN.toInt() + tStart[i + 1] else start
        return intArrayOf(tN[i], start, end)
    }

    /** `(startMs, endMs)` windows where the Moon is in [sign], from [fromMs]. */
    fun transitWindows(sign: Int, fromMs: Long, count: Int): List<Pair<Long, Long>> {
        val out = ArrayList<Pair<Long, Long>>()
        var i = indexAt(minutes(fromMs), mStart)
        while (i + 1 < mStart.size && out.size < count) {
            if (mSign[i] == sign) {
                out.add(Pair(BASE_MS + mStart[i] * 60000L, BASE_MS + mStart[i + 1] * 60000L))
                while (i + 1 < mStart.size && mSign[i] == sign) i++
            } else {
                i++
            }
        }
        return out
    }

    private fun ist(ms: Long): Calendar {
        val c = Calendar.getInstance(istZone)
        c.timeInMillis = ms
        return c
    }

    // ---- Vakya sunrise / sunset (Vakyakarana III.6-9, I.14b-16a) -------------
    // 06:00 / 18:00 local mean time +/- half Cara + Bhujantara, in IST. Same
    // formulas as lib/core/vakya.dart and VakyaModel.sunriseJdLocal.
    private fun posMod(x: Double, m: Double): Double {
        val r = x % m
        return if (r < 0) r + m else r
    }

    private fun kaliDaysFromJdUtc(jdUtc: Double): Double = jdUtc + UJJAIN_LON / 360.0 + 0.25 - KALI_EPOCH_JDN

    private fun kaliDaysToYearStart(y: Int): Double = 365.25 * y + (5.0 * y - 1237.0) / 576.0

    private fun kaliYearOf(k: Double): Int {
        var y = ((k - (-1237.0 / 576.0)) / (365.25 + 5.0 / 576.0)).toInt()
        while (kaliDaysToYearStart(y) > k) y--
        while (kaliDaysToYearStart(y + 1) <= k) y++
        return y
    }

    private fun sunLonDeg(jdUtc: Double): Double {
        val n = kaliDaysFromJdUtc(jdUtc)
        val y = kaliYearOf(n)
        val elapsed = n - kaliDaysToYearStart(y)
        val i = floor(elapsed / 10.0).toInt().coerceIn(0, BHUPA.size - 1)
        val frac = (elapsed - 10.0 * i) / 10.0
        val a = BHUPA[i]
        val b = BHUPA[(i + 1).coerceAtMost(BHUPA.size - 1)]
        val bhupa = a + (b - a) * frac
        return posMod(elapsed * 60.0 - bhupa, ARC360) / 60.0
    }

    private fun bookPrecession(kaliYears: Int): Double {
        val k = kaliYears.toDouble()
        val p = ((k - 3600.0) - (k - 3600.0) / 121.0) / 60.0
        return if (p > 24.0) 48.0 - p else p
    }

    private fun risingAyanamsaUtc(jdUtc: Double): Double = bookPrecession(kaliYearOf(kaliDaysFromJdUtc(jdUtc)))

    private fun bhujantaraVinadis(sunDeg: Double): Double {
        val x = posMod(sunDeg, 360.0) / 30.0
        val i = floor(x).toInt()
        val frac = x - i
        val prevEnd = BHUJANTARA[(i - 1 + 12) % 12]
        val thisEnd = BHUJANTARA[i % 12]
        return prevEnd + (thisEnd - prevEnd) * frac
    }

    private fun caraVinadis(sayanaSunDeg: Double, shadow: Double): Double {
        val lon = posMod(sayanaSunDeg, 360.0)
        val sign = if (lon < 180.0) -1.0 else 1.0
        val bhuja = when {
            lon < 90.0 -> lon
            lon < 180.0 -> 180.0 - lon
            lon < 270.0 -> lon - 180.0
            else -> 360.0 - lon
        }
        var total = 0.0
        for (i in 0..2) {
            val part = (bhuja - 30.0 * i).coerceIn(0.0, 30.0)
            total += CARA_PER_SHADOW[i] * shadow * part / 30.0
        }
        return sign * total
    }

    private fun halfCaraAndBhujantara(jdLmt: Double, lat: Double, lon: Double): DoubleArray {
        val jdUtc = jdLmt - lon / 360.0
        val sun = sunLonDeg(jdUtc)
        val sayana = posMod(sun + risingAyanamsaUtc(jdUtc), 360.0)
        val shadow = 12.0 * tan(Math.toRadians(lat))
        return doubleArrayOf(0.5 * caraVinadis(sayana, shadow), bhujantaraVinadis(sun))
    }

    private fun sunriseJdLocal(jdLocal: Double, lat: Double, lon: Double): Double {
        val jdMidnight = floor(jdLocal - 0.5) + 0.5
        val meanRiseLmt = jdMidnight + 0.25
        val hb = halfCaraAndBhujantara(meanRiseLmt, lat, lon)
        val sunriseLmt = meanRiseLmt + (hb[0] + hb[1]) / 3600.0
        val zone = (lon - 5.5 * 15.0) / 15.0 / 24.0
        return sunriseLmt - zone
    }

    private fun sunsetJdLocal(jdLocal: Double, lat: Double, lon: Double): Double {
        val jdMidnight = floor(jdLocal - 0.5) + 0.5
        val meanSetLmt = jdMidnight + 0.75
        val hb = halfCaraAndBhujantara(meanSetLmt, lat, lon)
        val sunsetLmt = meanSetLmt + (-hb[0] + hb[1]) / 3600.0
        val zone = (lon - 5.5 * 15.0) / 15.0 / 24.0
        return sunsetLmt - zone
    }

    fun sunriseFor(ms: Long, lat: Double, lon: Double): Long {
        val jdLocal = ms / 86400000.0 + 2440587.5 + 5.5 / 24.0
        val rise = sunriseJdLocal(jdLocal, lat, lon)
        return ((rise - 5.5 / 24.0 - 2440587.5) * 86400000.0).roundToLong()
    }

    fun sunsetFor(ms: Long, lat: Double, lon: Double): Long {
        val jdLocal = ms / 86400000.0 + 2440587.5 + 5.5 / 24.0
        val set = sunsetJdLocal(jdLocal, lat, lon)
        return ((set - 5.5 / 24.0 - 2440587.5) * 86400000.0).roundToLong()
    }

    fun tithiAtSunriseToday(lat: Double, lon: Double, nowMs: Long): Int =
        at(sunriseFor(nowMs, lat, lon))[0]

    fun tithiAtSunsetToday(lat: Double, lon: Double, nowMs: Long): Int =
        at(sunsetFor(nowMs, lat, lon))[0]

    fun dayStart(ms: Long): Long {
        val c = ist(ms)
        c.set(Calendar.HOUR_OF_DAY, 0)
        c.set(Calendar.MINUTE, 0)
        c.set(Calendar.SECOND, 0)
        c.set(Calendar.MILLISECOND, 0)
        return c.timeInMillis
    }

    fun tithiName(n: Int, ta: Boolean): String {
        val i = (n - 1).coerceIn(0, 29)
        return if (ta) tithiNamesTa[i] else tithiNamesEn[i]
    }
}
