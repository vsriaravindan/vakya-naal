package app.vakyanaal.calendar

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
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

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        SchedulerNative.schedule(applicationContext)
        SchedulerNative.scheduleAlerts(applicationContext)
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

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }
}
