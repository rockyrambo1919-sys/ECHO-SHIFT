package com.echoshift.installer

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.widget.Toast
import androidx.core.content.FileProvider
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import java.io.File
import java.net.HttpURLConnection
import java.net.URL

class EchoShiftInstallerPlugin(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName() = "EchoShiftInstaller"

    @UsedByGodot
    fun downloadAndInstallApk(apkUrl: String) {
        if (!apkUrl.startsWith("https://")) {
            showMessage("Update-Link ist nicht sicher")
            return
        }
        Thread {
            var connection: HttpURLConnection? = null
            try {
                val updatesDir = File(activity.cacheDir, "updates")
                if (!updatesDir.exists() && !updatesDir.mkdirs()) {
                    throw IllegalStateException("Update-Ordner konnte nicht erstellt werden")
                }
                val apkFile = File(updatesDir, "ECHO_SHIFT_update.apk")
                connection = (URL(apkUrl).openConnection() as HttpURLConnection).apply {
                    connectTimeout = 15000
                    readTimeout = 120000
                    instanceFollowRedirects = true
                }
                connection.connect()
                if (connection.responseCode != HttpURLConnection.HTTP_OK) {
                    throw IllegalStateException("HTTP ${connection.responseCode}")
                }
                connection.inputStream.use { input ->
                    apkFile.outputStream().use { output -> input.copyTo(output) }
                }
                if (apkFile.length() < 1024L) throw IllegalStateException("APK-Datei ist unvollständig")
                runOnHostThread { launchInstaller(apkFile) }
            } catch (error: Exception) {
                runOnHostThread { showMessage("APK-Update fehlgeschlagen: ${error.message ?: "unbekannter Fehler"}") }
            } finally {
                connection?.disconnect()
            }
        }.start()
    }

    private fun launchInstaller(apkFile: File) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !activity.packageManager.canRequestPackageInstalls()) {
            val settingsIntent = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${activity.packageName}")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            activity.startActivity(settingsIntent)
            showMessage("Bitte ECHO SHIFT erlauben, APKs zu installieren. Danach Update erneut starten.")
            return
        }
        val apkUri = FileProvider.getUriForFile(activity,
            "${activity.packageName}.echo.shift.fileprovider", apkFile)
        val installIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(apkUri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        activity.startActivity(installIntent)
    }

    private fun showMessage(message: String) {
        runOnHostThread { Toast.makeText(activity, message, Toast.LENGTH_LONG).show() }
    }
}
