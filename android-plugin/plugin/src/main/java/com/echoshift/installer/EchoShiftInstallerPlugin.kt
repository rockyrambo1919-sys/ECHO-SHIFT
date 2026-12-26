package com.echoshift.installer

import android.app.Activity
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
import java.security.MessageDigest

class EchoShiftInstallerPlugin(godot: Godot) : GodotPlugin(godot) {
    override fun getPluginName() = "EchoShiftInstaller"

    @UsedByGodot
    fun downloadAndInstallApk(apkUrl: String, expectedSha256: String) {
        val host = activity
        if (host == null) {
            showMessage("Android-Aktivität ist nicht verfügbar")
            return
        }
        if (!apkUrl.startsWith("https://")) {
            showMessage("Update-Link ist nicht sicher")
            return
        }
        if (!expectedSha256.matches(Regex("(?i)^[a-f0-9]{64}$"))) {
            showMessage("Update-Prüfsumme fehlt oder ist ungültig")
            return
        }
        Thread {
            var connection: HttpURLConnection? = null
            val updatesDir = File(host.cacheDir, "updates")
            val tempFile = File(updatesDir, "ECHO_SHIFT_update.apk.part")
            val apkFile = File(updatesDir, "ECHO_SHIFT_update.apk")
            try {
                if (!updatesDir.exists() && !updatesDir.mkdirs()) {
                    throw IllegalStateException("Update-Ordner konnte nicht erstellt werden")
                }
                connection = (URL(apkUrl).openConnection() as HttpURLConnection).apply {
                    connectTimeout = 15000
                    readTimeout = 120000
                    instanceFollowRedirects = true
                }
                connection.connect()
                if (connection.responseCode != HttpURLConnection.HTTP_OK) {
                    throw IllegalStateException("HTTP ${connection.responseCode}")
                }
                val declaredLength = connection.contentLengthLong
                if (declaredLength > MAX_APK_BYTES) {
                    throw IllegalStateException("APK ist zu groß")
                }
                val digest = MessageDigest.getInstance("SHA-256")
                var downloaded = 0L
                connection.inputStream.use { input ->
                    tempFile.outputStream().buffered().use { output ->
                        val buffer = ByteArray(64 * 1024)
                        while (true) {
                            val count = input.read(buffer)
                            if (count < 0) break
                            downloaded += count
                            if (downloaded > MAX_APK_BYTES) {
                                throw IllegalStateException("APK überschreitet die Größenbegrenzung")
                            }
                            digest.update(buffer, 0, count)
                            output.write(buffer, 0, count)
                        }
                    }
                }
                if (downloaded < 1024L || (declaredLength >= 0 && downloaded != declaredLength)) {
                    throw IllegalStateException("APK-Datei ist unvollständig")
                }
                val actualSha256 = digest.digest().joinToString("") { "%02x".format(it) }
                if (!actualSha256.equals(expectedSha256, ignoreCase = true)) {
                    throw SecurityException("SHA-256-Prüfung fehlgeschlagen – Update verworfen")
                }
                if (apkFile.exists() && !apkFile.delete()) {
                    throw IllegalStateException("Alte Update-Datei konnte nicht ersetzt werden")
                }
                if (!tempFile.renameTo(apkFile)) {
                    throw IllegalStateException("Geprüfte APK konnte nicht gespeichert werden")
                }
                host.runOnUiThread { launchInstaller(host, apkFile) }
            } catch (error: Exception) {
                tempFile.delete()
                val message = "APK-Update fehlgeschlagen: ${error.message ?: "unbekannter Fehler"}"
                host.runOnUiThread { Toast.makeText(host, message, Toast.LENGTH_LONG).show() }
            } finally {
                connection?.disconnect()
            }
        }.start()
    }

    private fun launchInstaller(host: Activity, apkFile: File) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !host.packageManager.canRequestPackageInstalls()) {
            val settingsIntent = Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                Uri.parse("package:${host.packageName}")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            host.startActivity(settingsIntent)
            showMessage("Bitte ECHO SHIFT erlauben, APKs zu installieren. Danach Update erneut starten.")
            return
        }
        val apkUri = FileProvider.getUriForFile(host,
            "${host.packageName}.echo.shift.fileprovider", apkFile)
        val installIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(apkUri, "application/vnd.android.package-archive")
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        host.startActivity(installIntent)
    }

    private fun showMessage(message: String) {
        val host = activity ?: return
        host.runOnUiThread { Toast.makeText(host, message, Toast.LENGTH_LONG).show() }
    }

    companion object {
        private const val MAX_APK_BYTES = 300L * 1024L * 1024L
    }
}
