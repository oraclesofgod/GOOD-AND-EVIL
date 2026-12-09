package com.elohims.goodandevil.updater

import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import java.io.File

class GoodAndEvilInstallerPlugin(godot: Godot) : GodotPlugin(godot) {
    @Volatile
    private var lastInstallError: String = ""

    override fun getPluginName(): String = "GoodAndEvilInstaller"

    @UsedByGodot
    fun getNetworkStatus(): String {
        val host = activity ?: return "Network status unavailable"
        val manager = host.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = manager.activeNetwork ?: return "Offline"
        val capabilities = manager.getNetworkCapabilities(network) ?: return "Offline"
        val transport = when {
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "Wi-Fi"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "Mobile data"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "Ethernet"
            else -> "Network connected"
        }
        return if (capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_VALIDATED)) "$transport · Internet available" else "$transport · Limited connection"
    }

    @UsedByGodot
    fun canInstallPackages(): Boolean {
        val host = activity ?: return false
        return Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
            host.packageManager.canRequestPackageInstalls()
    }

    @UsedByGodot
    fun getLastInstallError(): String = lastInstallError

    @UsedByGodot
    fun openInstallPermissionSettings() {
        val host = activity ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            host.runOnUiThread {
                try {
                    val intent = Intent(
                        Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                        Uri.parse("package:${host.packageName}")
                    )
                    host.startActivity(intent)
                } catch (error: Exception) {
                    lastInstallError = "Could not open install permission settings: ${error.javaClass.simpleName}: ${error.message}"
                }
            }
        }
    }

    @UsedByGodot
    fun installApk(absolutePath: String): Boolean {
        lastInstallError = ""
        val host = activity ?: run {
            lastInstallError = "Android activity is unavailable."
            return false
        }
        val apk = File(absolutePath)
        if (!apk.exists() || !apk.isFile || apk.length() <= 0L) {
            lastInstallError = "Downloaded APK is missing or empty: $absolutePath"
            return false
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            !host.packageManager.canRequestPackageInstalls()
        ) {
            lastInstallError = "This app has not been granted permission to install packages."
            openInstallPermissionSettings()
            return false
        }

        return try {
            val uri = FileProvider.getUriForFile(
                host,
                "${host.packageName}.updater.fileprovider",
                apk
            )
            host.runOnUiThread {
                try {
                    val intent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, "application/vnd.android.package-archive")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    host.startActivity(intent)
                } catch (error: Exception) {
                    lastInstallError = "Android installer could not be opened: ${error.javaClass.simpleName}: ${error.message}"
                }
            }
            true
        } catch (error: Exception) {
            lastInstallError = "Could not prepare APK for installation: ${error.javaClass.simpleName}: ${error.message}"
            false
        }
    }
}
