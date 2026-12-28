package app.vakyanaal.calendar

import android.Manifest
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingImportResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        SchedulerNative.schedule(applicationContext)
        SchedulerNative.scheduleAlerts(applicationContext)
        SchedulerNative.scheduleMorning(applicationContext)
        SchedulerNative.schedulePersonal(applicationContext)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.vakyanaal/native")
            .setMethodCallHandler { call, result ->
                val ctx: Context = applicationContext
                when (call.method) {
                    "scheduleJobs" -> {
                        SchedulerNative.schedule(ctx)
                        SchedulerNative.scheduleAlerts(ctx)
                        SchedulerNative.scheduleMorning(ctx)
                        SchedulerNative.schedulePersonal(ctx)
                        result.success(null)
                    }
                    "evaluateNow" -> worker.execute {
                        try {
                            SchedulerNative.evaluate(ctx)
                        } catch (_: Throwable) {
                        }
                        runOnUiThread { result.success(null) }
                    }
                    "checkChandraNow" -> worker.execute {
                        try {
                            ChandraAlertsNative.checkAndNotify(ctx)
                        } catch (_: Throwable) {
                        }
                        runOnUiThread { result.success(null) }
                    }
                    "syncState" -> {
                        val state = call.argument<String>("state")
                        if (state != null) DinamState.write(ctx, state)
                        result.success(null)
                    }
                    "shareCard" -> {
                        val path = call.argument<String>("path") ?: ""
                        val pdf = call.argument<Boolean>("pdf") ?: false
                        worker.execute {
                            val msg = ShareNative.shareCard(ctx, path, pdf)
                            runOnUiThread { result.success(msg) }
                        }
                    }
                    "exportBackup" -> {
                        val json = call.argument<String>("json") ?: ""
                        worker.execute {
                            val msg = ShareNative.exportBackup(ctx, json)
                            runOnUiThread { result.success(msg) }
                        }
                    }
                    "importBackup" -> {
                        try {
                            pendingImportResult?.success(null)
                            pendingImportResult = result
                            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "*/*"
                                putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("application/json", "text/plain"))
                            }
                            startActivityForResult(intent, 732)
                        } catch (t: Throwable) {
                            pendingImportResult = null
                            result.success(null)
                        }
                    }
                    "captureWallpaper" -> worker.execute {
                        val ok = WallpaperEngineNative.captureCurrent(ctx)
                        runOnUiThread { result.success(ok) }
                    }
                    "applyWallpaper" -> {
                        val path = call.argument<String>("path") ?: ""
                        val manual = call.argument<Boolean>("manual") ?: false
                        worker.execute {
                            val msg = WallpaperEngineNative.apply(ctx, path, manual)
                            runOnUiThread { result.success(msg) }
                        }
                    }
                    "restoreWallpaper" -> {
                        val fallback = call.argument<String>("fallback") ?: ""
                        worker.execute {
                            val msg = WallpaperEngineNative.restore(ctx, fallback)
                            runOnUiThread { result.success(msg) }
                        }
                    }
                    "requestNotificationPermission" -> {
                        if (Build.VERSION.SDK_INT < 33 ||
                            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
                        ) {
                            result.success(true)
                        } else {
                            pendingPermissionResult?.success(false)
                            pendingPermissionResult = result
                            try {
                                requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 731)
                            } catch (t: Throwable) {
                                pendingPermissionResult = null
                                result.success(false)
                            }
                        }
                    }
                    "pinWidget" -> {
                        try {
                            val mgr = AppWidgetManager.getInstance(this@MainActivity)
                            if (Build.VERSION.SDK_INT >= 26 && mgr.isRequestPinAppWidgetSupported) {
                                val ok = mgr.requestPinAppWidget(
                                    ComponentName(this@MainActivity, CalendarWidgetProvider::class.java),
                                    null,
                                    null,
                                )
                                result.success(ok)
                            } else {
                                result.success(false)
                            }
                        } catch (t: Throwable) {
                            Log.e("DinamWidget", "pin failed: ${t.message}")
                            result.success(false)
                        }
                    }
                    else -> result.notImplemented()
                }
            }

        // Test-only bridge: lets the emulator integration test write screenshot
        // markers straight to logcat for scripts/capture_screenshots.sh.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "app.vakyanaal/e2e")
            .setMethodCallHandler { call, result ->
                if (call.method == "log") {
                    Log.i("VKNAAL", call.arguments as? String ?: "")
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 731) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            pendingPermissionResult?.success(granted)
            pendingPermissionResult = null
            if (granted) {
                worker.execute {
                    try {
                        ChandraAlertsNative.checkAndNotify(applicationContext)
                    } catch (_: Throwable) {
                    }
                }
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 732) {
            val res = pendingImportResult
            pendingImportResult = null
            if (res == null) return
            if (resultCode != RESULT_OK || data?.data == null) {
                res.success(null)
                return
            }
            try {
                val uri: Uri = data.data!!
                val text = contentResolver.openInputStream(uri)?.bufferedReader()?.use { it.readText() }
                res.success(text)
            } catch (t: Throwable) {
                res.success(null)
            }
        }
    }

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}
