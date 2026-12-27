package com.luizk.shudian

import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest
import java.util.concurrent.Executors

/** Shudian's FileProvider for the downloaded updates (`cache/updates/`). */
class UpdateFileProvider : FileProvider()

class MainActivity : FlutterActivity() {
    private val io = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler(::onUpdatesCall)
    }

    override fun onDestroy() {
        io.shutdown()
        super.onDestroy()
    }

    private fun updatesDir(): File = File(cacheDir, "updates").apply { mkdirs() }

    /** The APK at the call's `path`, only inside [updatesDir]. */
    private fun apkOf(call: MethodCall): File? {
        val path = call.argument<String>("path") ?: return null
        val file = File(path).canonicalFile
        val dir = updatesDir().canonicalFile
        return if (file.parentFile == dir && file.isFile) file else null
    }

    private fun onUpdatesCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "updatesDir" -> result.success(updatesDir().absolutePath)
            "sha256" -> {
                val file = apkOf(call) ?: return result.error("bad_path", null, null)
                io.execute {
                    val hash = runCatching { sha256(file) }
                    runOnUiThread {
                        hash.fold(
                            { result.success(it) },
                            { result.error("io", it.message, null) },
                        )
                    }
                }
            }
            "canInstall" -> result.success(
                Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                    packageManager.canRequestPackageInstalls(),
            )
            "openInstallSettings" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    try {
                        startActivity(
                            Intent(
                                Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:$packageName"),
                            ),
                        )
                    } catch (e: ActivityNotFoundException) {
                        return result.error("no_settings", e.message, null)
                    }
                }
                result.success(null)
            }
            "install" -> {
                val file = apkOf(call) ?: return result.error("bad_path", null, null)
                val uri = FileProvider.getUriForFile(this, "$packageName.updates", file)
                val intent = Intent(Intent.ACTION_VIEW)
                    .setDataAndType(uri, "application/vnd.android.package-archive")
                    .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
                try {
                    startActivity(intent)
                    result.success(null)
                } catch (e: ActivityNotFoundException) {
                    result.error("no_installer", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun sha256(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { input ->
            val buffer = ByteArray(DEFAULT_BUFFER_SIZE * 8)
            while (true) {
                val read = input.read(buffer)
                if (read < 0) break
                digest.update(buffer, 0, read)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }

    private companion object {
        const val CHANNEL = "shudian/updates"
    }
}
