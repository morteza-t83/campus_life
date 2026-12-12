package ir.sharif.mp.s401105764

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.DocumentsContract
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterFragmentActivity() {
    // Leave room for the channel payload, decoded JSON, and embedded media.
    private val backupSizeLimit = Runtime.getRuntime().maxMemory() / 4
    private var pendingBackup: Pair<ByteArray, MethodChannel.Result>? = null
    private var pendingRestore: MethodChannel.Result? = null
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
        MethodChannel(messenger, "campus_life/backup").setMethodCallHandler { call, result ->
            if (call.method == "pick") {
                pickBackup(result)
            } else if (call.method != "save") {
                result.notImplemented()
            } else if (pendingBackup != null || pendingRestore != null) {
                result.error("export_pending", null, null)
            } else {
                try {
                    val bytes = requireNotNull(call.argument<ByteArray>("bytes"))
                    if (bytes.size > backupSizeLimit) {
                        result.error("backup_too_large", null, null)
                        return@setMethodCallHandler
                    }
                    val name = requireNotNull(call.argument<String>("name"))
                    val picker = Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE)
                        .setType("application/json")
                        .putExtra(Intent.EXTRA_TITLE, name)
                    pendingBackup = bytes to result
                    startActivityForResult(picker, CREATE_BACKUP)
                } catch (failure: Exception) {
                    pendingBackup = null
                    result.error("export_failed", failure.message, null)
                }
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

    @Deprecated("Uses the activity result API provided by FlutterFragmentActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == OPEN_BACKUP) {
            readBackup(resultCode, data?.data)
            return
        }
        if (requestCode != CREATE_BACKUP) return
        val (bytes, result) = pendingBackup ?: return
        if (resultCode == RESULT_CANCELED) {
            pendingBackup = null
            result.success(false)
            return
        }
        val destination = data?.data
        if (resultCode != RESULT_OK || destination == null) {
            pendingBackup = null
            result.error("export_failed", null, null)
            return
        }
        Thread {
            val failure = runCatching {
                val output = checkNotNull(contentResolver.openOutputStream(destination, "wt"))
                output.use { it.write(bytes) }
            }.exceptionOrNull()
            if (failure != null) {
                runCatching { DocumentsContract.deleteDocument(contentResolver, destination) }
            }
            runOnUiThread {
                pendingBackup = null
                if (failure == null) result.success(true)
                else result.error("export_failed", failure.message, null)
            }
        }.start()
    }

    private fun pickBackup(result: MethodChannel.Result) {
        if (pendingBackup != null || pendingRestore != null) {
            result.error("backup_pending", null, null)
            return
        }
        try {
            // Some document providers label JSON as plain text or binary data.
            val picker = Intent(Intent.ACTION_OPEN_DOCUMENT)
                .addCategory(Intent.CATEGORY_OPENABLE)
                .setType("*/*")
                .putExtra(
                    Intent.EXTRA_MIME_TYPES,
                    arrayOf("application/json", "text/plain", "application/octet-stream")
                )
            pendingRestore = result
            startActivityForResult(picker, OPEN_BACKUP)
        } catch (failure: Exception) {
            pendingRestore = null
            result.error("import_failed", failure.message, null)
        }
    }

    private fun readBackup(resultCode: Int, source: Uri?) {
        val result = pendingRestore ?: return
        if (resultCode != RESULT_OK || source == null) {
            pendingRestore = null
            if (resultCode == RESULT_CANCELED) result.success(null)
            else result.error("import_failed", null, null)
            return
        }
        Thread {
            val read = runCatching {
                checkNotNull(contentResolver.openInputStream(source)).use { input ->
                    val output = ByteArrayOutputStream()
                    val buffer = ByteArray(DEFAULT_BUFFER_SIZE)
                    while (true) {
                        val count = input.read(buffer)
                        if (count < 0) break
                        if (output.size().toLong() + count > backupSizeLimit) throw BackupTooLarge()
                        output.write(buffer, 0, count)
                    }
                    output.toByteArray()
                }
            }
            runOnUiThread {
                pendingRestore = null
                read.fold(
                    onSuccess = result::success,
                    onFailure = {
                        val code = if (it is BackupTooLarge) "backup_too_large" else "import_failed"
                        result.error(code, it.message, null)
                    }
                )
            }
        }.start()
    }

    private class BackupTooLarge : Exception()

    private companion object {
        const val CREATE_BACKUP = 21
        const val OPEN_BACKUP = 22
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
