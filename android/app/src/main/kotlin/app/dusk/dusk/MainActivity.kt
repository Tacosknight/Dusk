package app.dusk.dusk

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        const val ACTION_QUICK_CRISIS = "app.dusk.ACTION_QUICK_CRISIS"
        private const val BATTERY_CHANNEL = "app.dusk/battery_optimization"
        private const val BACKUP_FILES_CHANNEL = "app.dusk/backup_files"
        private const val QUICK_CRISIS_CHANNEL = "app.dusk/quick_crisis"
        private const val EXTERNAL_LINKS_CHANNEL = "app.dusk/external_links"
        private const val REQ_CREATE_BACKUP = 4101
        private const val REQ_OPEN_BACKUP = 4102
    }

    private var pendingBackupResult: MethodChannel.Result? = null
    private var pendingExportContent: String? = null
    private var quickCrisisChannel: MethodChannel? = null
    private var pendingQuickCrisisTrigger: Boolean = false
    private var quickCrisisListenerReady: Boolean = false

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        handleQuickCrisisIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleQuickCrisisIntent(intent)
    }

    private fun handleQuickCrisisIntent(incomingIntent: Intent?) {
        if (incomingIntent?.action != ACTION_QUICK_CRISIS) {
            return
        }
        // Efface l'action pour éviter un doublon lors d'une rotation / reprise.
        incomingIntent.action = Intent.ACTION_MAIN
        val channel = quickCrisisChannel
        if (channel != null && quickCrisisListenerReady) {
            channel.invokeMethod("onQuickCrisisTrigger", null)
        } else {
            pendingQuickCrisisTrigger = true
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BATTERY_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isIgnoringBatteryOptimizations" -> {
                    val ignoring = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                        pm.isIgnoringBatteryOptimizations(packageName)
                    } else {
                        true
                    }
                    result.success(ignoring)
                }

                "openBatteryOptimizationSettings" -> {
                    try {
                        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                        } else {
                            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                                data = Uri.parse("package:$packageName")
                            }
                        }
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BACKUP_FILES_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveJsonFile" -> {
                    if (pendingBackupResult != null) {
                        result.error("BUSY", "Une opération de fichier est déjà en cours.", null)
                        return@setMethodCallHandler
                    }
                    val filename = call.argument<String>("filename") ?: "dusk_backup.json"
                    val content = call.argument<String>("content") ?: ""
                    pendingBackupResult = result
                    pendingExportContent = content

                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/json"
                        putExtra(Intent.EXTRA_TITLE, filename)
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, REQ_CREATE_BACKUP)
                }

                "pickJsonFile" -> {
                    if (pendingBackupResult != null) {
                        result.error("BUSY", "Une opération de fichier est déjà en cours.", null)
                        return@setMethodCallHandler
                    }
                    pendingBackupResult = result

                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        putExtra(
                            Intent.EXTRA_MIME_TYPES,
                            arrayOf("application/json", "text/plain", "application/octet-stream"),
                        )
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, REQ_OPEN_BACKUP)
                }

                else -> result.notImplemented()
            }
        }

        val crisisChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            QUICK_CRISIS_CHANNEL,
        )
        quickCrisisChannel = crisisChannel
        crisisChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "consumePendingQuickCrisis" -> {
                    quickCrisisListenerReady = true
                    val shouldTrigger = pendingQuickCrisisTrigger
                    pendingQuickCrisisTrigger = false
                    result.success(shouldTrigger)
                }

                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            EXTERNAL_LINKS_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openUrl" -> {
                    val rawUrl = call.argument<String>("url")
                    if (rawUrl.isNullOrBlank()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(rawUrl)).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    } catch (e: Exception) {
                        result.success(false)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        when (requestCode) {
            REQ_CREATE_BACKUP -> {
                val callback = pendingBackupResult
                val content = pendingExportContent
                pendingBackupResult = null
                pendingExportContent = null
                if (callback == null) return

                if (resultCode != Activity.RESULT_OK || data?.data == null) {
                    callback.success(false)
                    return
                }
                try {
                    contentResolver.openOutputStream(data.data!!)?.use { stream ->
                        stream.write((content ?: "").toByteArray(Charsets.UTF_8))
                        stream.flush()
                    }
                    callback.success(true)
                } catch (e: Exception) {
                    callback.error("WRITE_FAILED", e.message, null)
                }
            }

            REQ_OPEN_BACKUP -> {
                val callback = pendingBackupResult
                pendingBackupResult = null
                if (callback == null) return

                if (resultCode != Activity.RESULT_OK || data?.data == null) {
                    callback.success(null)
                    return
                }
                try {
                    val text = contentResolver.openInputStream(data.data!!)?.use { stream ->
                        stream.bufferedReader(Charsets.UTF_8).readText()
                    }
                    callback.success(text)
                } catch (e: Exception) {
                    callback.error("READ_FAILED", e.message, null)
                }
            }
        }
    }
}
