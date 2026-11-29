package com.akashiverse.zenmath

import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.Intent
import android.content.IntentSender
import android.content.pm.PackageInstaller
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "com.akashiverse.zenmath/platform"
    private var pendingSession: PackageInstaller.Session? = null
    private var pendingIntentSender: IntentSender? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openUrl" -> {
                        val url = call.argument<String>("url") ?: ""
                        result.success(openUrl(url))
                    }
                    "getAppInfo" -> {
                        result.success(getAppInfo())
                    }
                    "canRequestPackageInstalls" -> {
                        result.success(canRequestPackageInstalls())
                    }
                    "openInstallPermissionSettings" -> {
                        result.success(openInstallPermissionSettings())
                    }
                    "installApk" -> {
                        val apkPath = call.argument<String>("apkPath") ?: ""
                        val commitOnStop = call.argument<Boolean>("commitOnStop") ?: false
                        installApk(apkPath, commitOnStop, result)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onStop() {
        super.onStop()
        val session = pendingSession
        val sender = pendingIntentSender
        if (session != null && sender != null) {
            pendingSession = null
            pendingIntentSender = null
            try {
                session.commit(sender)
                session.close()
            } catch (_: Exception) {
                try {
                    session.abandon()
                } catch (_: Exception) {
                }
            }
        }
    }

    override fun onDestroy() {
        clearPendingSession()
        super.onDestroy()
    }

    private fun clearPendingSession() {
        val session = pendingSession
        pendingSession = null
        pendingIntentSender = null
        if (session != null) {
            try {
                session.abandon()
            } catch (_: Exception) {
            }
        }
    }

    private fun openUrl(url: String): Boolean {
        if (url.isBlank()) return false
        return try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: Exception) {
            false
        }
    }

    private fun isSelfInstaller(): Boolean {
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                packageManager.getInstallSourceInfo(packageName).installingPackageName == packageName
            } else {
                @Suppress("DEPRECATION")
                packageManager.getInstallerPackageName(packageName) == packageName
            }
        } catch (_: Exception) {
            false
        }
    }

    private fun getAppInfo(): Map<String, Any> {
        val packageInfo = packageManager.getPackageInfo(packageName, 0)
        val versionName = packageInfo.versionName ?: ""
        val versionCode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.longVersionCode.toInt()
        } else {
            @Suppress("DEPRECATION")
            packageInfo.versionCode
        }
        return mapOf(
            "versionName" to versionName,
            "versionCode" to versionCode,
            "sdkInt" to Build.VERSION.SDK_INT,
            "isSelfInstaller" to isSelfInstaller()
        )
    }

    private fun canRequestPackageInstalls(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            packageManager.canRequestPackageInstalls()
        } else {
            true
        }
    }

    private fun openInstallPermissionSettings(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return true
        }
        return try {
            val intent = Intent(
                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:$packageName")
            )
            startActivity(intent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun installApk(
        apkPath: String,
        commitOnStop: Boolean,
        result: MethodChannel.Result
    ) {
        val apkFile = File(apkPath)
        if (!apkFile.exists()) {
            result.error("FILE_NOT_FOUND", "APK file not found at $apkPath", null)
            return
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !canRequestPackageInstalls()) {
            result.success("permission_required")
            return
        }

        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            try {
                val uri = FileProvider.getUriForFile(
                    this,
                    "$packageName.fileprovider",
                    apkFile
                )
                val intent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(uri, "application/vnd.android.package-archive")
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                startActivity(intent)
                result.success("pending_user_action")
            } catch (e: Exception) {
                result.error("INSTALL_FAILED", e.message, null)
            }
            return
        }

        try {
            clearPendingSession()
            val packageInstaller = packageManager.packageInstaller
            val params = PackageInstaller.SessionParams(
                PackageInstaller.SessionParams.MODE_FULL_INSTALL
            )
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                params.setRequireUserAction(
                    PackageInstaller.SessionParams.USER_ACTION_NOT_REQUIRED
                )
            }

            val sessionId = packageInstaller.createSession(params)
            val session = packageInstaller.openSession(sessionId)

            session.openWrite("base.apk", 0, apkFile.length()).use { out ->
                apkFile.inputStream().use { input ->
                    input.copyTo(out)
                }
                session.fsync(out)
            }

            val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
            val receiverIntent = Intent(this, UpdateInstallReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                this,
                sessionId,
                receiverIntent,
                flags
            )

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                commitOnStop &&
                isSelfInstaller()
            ) {
                pendingSession = session
                pendingIntentSender = pendingIntent.intentSender
                result.success("queued_on_stop")
            } else {
                session.commit(pendingIntent.intentSender)
                session.close()
                val status = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    "committed"
                } else {
                    "pending_user_action"
                }
                result.success(status)
            }
        } catch (e: Exception) {
            clearPendingSession()
            result.error("INSTALL_FAILED", e.message, null)
        }
    }
}
