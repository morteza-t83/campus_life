package ir.sharif.mp.s401105764

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var selections: EventChannel.EventSink? = null
    private var pendingSelection: String? = null
    private var permissionResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "campus_life/reminders").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "reconcile" -> result.success(ReminderReceiver.reconcile(
                        this,
                        call.argument<List<Map<String, Any>>>("alerts")!!,
                        call.argument<Boolean>("persian")!!
                    ))
                    "permission" -> requestReminderPermission(result)
                    else -> result.notImplemented()
                }
            } catch (failure: Exception) {
                result.error("reminders", failure.message, null)
            }
        }
        EventChannel(messenger, "campus_life/reminder_selections").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                    selections = events
                    pendingSelection?.let(events::success)
                    pendingSelection = null
                }

                override fun onCancel(arguments: Any?) {
                    selections = null
                }
            }
        )
        acceptSelection(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        acceptSelection(intent)
    }

    private fun acceptSelection(intent: Intent) {
        val key = intent.getStringExtra(ReminderReceiver.SOURCE) ?: return
        intent.removeExtra(ReminderReceiver.SOURCE)
        val sink = selections
        if (sink == null) pendingSelection = key else sink.success(key)
    }

    private fun requestReminderPermission(result: MethodChannel.Result) {
        if (permissionResult != null) {
            result.error("permission_pending", null, null)
            return
        }
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED &&
            !getPreferences(MODE_PRIVATE).getBoolean("asked_notifications", false)
        ) {
            getPreferences(MODE_PRIVATE).edit().putBoolean("asked_notifications", true).apply()
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 20)
            permissionResult = result
            return
        }
        val intent = when {
            !ReminderReceiver.allowed(this) && Build.VERSION.SDK_INT >= 26 ->
                Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS)
                    .putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                    .putExtra(Settings.EXTRA_CHANNEL_ID, ReminderReceiver.CHANNEL)
                    .let { channelSettings ->
                        if (!getSystemService(NotificationManager::class.java).areNotificationsEnabled())
                            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
                        else channelSettings
                    }
            !ReminderReceiver.allowed(this) ->
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
            Build.VERSION.SDK_INT >= 31 && !ReminderReceiver.exact(this) ->
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName"))
            else -> null
        }
        intent?.let(::startActivity)
        result.success(null)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code == 20) {
            permissionResult?.success(null)
            permissionResult = null
        }
    }
}
