package com.elohims.goodandevil.updater

import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean

class GoodAndEvilAndroidUpdaterPlugin(godot: Godot) : GodotPlugin(godot) {
    @Volatile private var lastError: String = ""

    override fun getPluginName(): String = "GoodAndEvilAndroidUpdater"

    @UsedByGodot
    fun get_package_name(): String = activity?.packageName ?: ""

    @UsedByGodot
    fun get_version_code(): Long {
        val host = activity ?: return 0L
        return try {
            packageInfo(host.packageName, 0).longVersionCodeCompat()
        } catch (_: Exception) { 0L }
    }

    @UsedByGodot
    fun get_signing_cert_sha256(): String {
        val host = activity ?: return ""
        return try {
            val info = packageInfo(host.packageName, signingFlags())
            signerDigest(info)
        } catch (_: Exception) { "" }
    }

    @UsedByGodot
    fun inspect_apk(absolutePath: String): Map<String, Any> {
        val host = activity ?: return mapOf("error" to "Android activity unavailable")
        val apk = File(absolutePath)
        if (!apk.isFile || apk.length() <= 0L) return mapOf("error" to "APK missing or empty")
        return try {
            val info = host.packageManager.getPackageArchiveInfo(apk.absolutePath, signingFlags())
                ?: return mapOf("error" to "APK package metadata could not be read")
            mapOf(
                "package_name" to (info.packageName ?: ""),
                "version_code" to info.longVersionCodeCompat(),
                "signing_cert_sha256" to signerDigest(info)
            )
        } catch (error: Exception) {
            mapOf("error" to (error.message ?: error.javaClass.simpleName))
        }
    }

    @UsedByGodot
    fun can_install_packages(): Boolean {
        val host = activity ?: return false
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            host.packageManager.canRequestPackageInstalls()
    }

    @UsedByGodot
    fun open_install_permission_settings(): Boolean {
        val host = activity ?: return false
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return true
        return try {
            host.runOnUiThread {
                try {
                    host.startActivity(Intent(
                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:${host.packageName}")
                    ))
                } catch (error: Exception) {
                    lastError = "Unable to open install permission settings: ${error.message}"
                }
            }
            true
        } catch (error: Exception) {
            lastError = error.message ?: error.javaClass.simpleName
            false
        }
    }

    @UsedByGodot
    fun install_apk(absolutePath: String): Boolean {
        lastError = ""
        val host = activity ?: return fail("Android activity unavailable")
        val apk = File(absolutePath)
        if (!apk.isFile || apk.length() <= 0L) return fail("APK file missing or empty")
        if (!can_install_packages()) {
            open_install_permission_settings()
            return fail("Allow installation for this app, then retry")
        }
        return try {
            val uri = FileProvider.getUriForFile(
                host, "${host.packageName}.updater.fileprovider", apk
            )
            val completed = CountDownLatch(1)
            val cancelled = AtomicBoolean(false)
            val launched = AtomicBoolean(false)
            host.runOnUiThread {
                try {
                    if (cancelled.get()) return@runOnUiThread
                    val intent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, "application/vnd.android.package-archive")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    host.startActivity(intent)
                    launched.set(true)
                } catch (error: Exception) {
                    lastError = "Android package installer could not be opened: ${error.message}"
                } finally {
                    completed.countDown()
                }
            }
            if (!completed.await(10, TimeUnit.SECONDS)) {
                cancelled.set(true)
                return fail("Timed out waiting for Android to accept the package installer request")
            }
            if (!launched.get()) {
                return fail(lastError.ifBlank { "Android did not accept the package installer request" })
            }
            true
        } catch (error: Exception) {
            fail("Unable to prepare APK install: ${error.message}")
        }
    }

    @UsedByGodot
    fun get_last_error(): String = lastError

    private fun packageInfo(packageName: String, flags: Int): PackageInfo {
        val manager = activity!!.packageManager
        return if (Build.VERSION.SDK_INT >= 33) {
            manager.getPackageInfo(packageName, PackageManager.PackageInfoFlags.of(flags.toLong()))
        } else {
            @Suppress("DEPRECATION")
            manager.getPackageInfo(packageName, flags)
        }
    }

    @Suppress("DEPRECATION")
    private fun signingFlags(): Int {
        return if (Build.VERSION.SDK_INT >= 28) PackageManager.GET_SIGNING_CERTIFICATES
        else PackageManager.GET_SIGNATURES
    }

    private fun signerDigest(info: PackageInfo): String {
        val signatures = if (Build.VERSION.SDK_INT >= 28) {
            info.signingInfo?.apkContentsSigners
        } else {
            @Suppress("DEPRECATION") info.signatures
        } ?: return ""
        val first = signatures.firstOrNull() ?: return ""
        val digest = MessageDigest.getInstance("SHA-256").digest(first.toByteArray())
        return digest.joinToString("") { "%02x".format(it) }
    }

    @Suppress("DEPRECATION")
    private fun PackageInfo.longVersionCodeCompat(): Long {
        return if (Build.VERSION.SDK_INT >= 28) longVersionCode else versionCode.toLong()
    }

    private fun fail(message: String): Boolean {
        lastError = message
        return false
    }
}
