package app.vakyanaal.calendar

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class DailyReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent?) {
        try {
            SchedulerNative.evaluate(ctx)
        } catch (t: Throwable) {
            Log.e("DinamDaily", "evaluate failed: ${t.message}")
        }
        SchedulerNative.schedule(ctx)
        try {
            CalendarWidgetProvider.updateAll(ctx)
        } catch (_: Throwable) {
        }
    }
}

class MorningAlertReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent?) {
        DailyAlertsNative.notifyMorning(ctx)
    }
}

class PersonalAlertReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent?) {
        DailyAlertsNative.notifyPersonal(ctx)
    }
}

class ChandraAlertReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent?) {
        ChandraAlertsNative.checkAndNotify(ctx)
        SchedulerNative.scheduleAlerts(ctx)
    }
}

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(ctx: Context, intent: Intent?) {
        if (intent?.action == Intent.ACTION_BOOT_COMPLETED) {
            SchedulerNative.schedule(ctx)
            SchedulerNative.scheduleAlerts(ctx)
            SchedulerNative.scheduleMorning(ctx)
            SchedulerNative.schedulePersonal(ctx)
            try {
                CalendarWidgetProvider.updateAll(ctx)
            } catch (_: Throwable) {
            }
            try {
                SchedulerNative.evaluate(ctx)
            } catch (_: Throwable) {
            }
            try {
                ChandraAlertsNative.checkAndNotify(ctx)
            } catch (_: Throwable) {
            }
        }
    }
}
