package com.rudraksha.tknowage

import android.app.DownloadManager
import android.content.ContentValues
import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity : FlutterActivity() {
    private val channelName = "com.rudraksha.tknowage/invoice_downloads"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "saveToDownloads" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val fileName = call.argument<String>("fileName") ?: "invoice.pdf"
                        val mimeType = call.argument<String>("mimeType") ?: "application/pdf"
                        if (bytes == null || bytes.isEmpty()) {
                            result.error("INVALID_BYTES", "Invoice file content is empty.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val saved = saveBytesToDownloads(bytes, fileName, mimeType)
                            result.success(saved)
                        } catch (e: Exception) {
                            result.error("SAVE_FAILED", e.message ?: "Failed to save file.", null)
                        }
                    }

                    "openFile" -> {
                        val uriString = call.argument<String>("uri")
                        val mimeType = call.argument<String>("mimeType") ?: "application/pdf"
                        if (uriString.isNullOrBlank()) {
                            result.error("INVALID_URI", "Downloaded file URI is missing.", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val opened = openDownloadedFile(uriString, mimeType)
                            result.success(opened)
                        } catch (e: Exception) {
                            result.error("OPEN_FAILED", e.message ?: "Could not open file.", null)
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun saveBytesToDownloads(
        bytes: ByteArray,
        fileName: String,
        mimeType: String,
    ): Map<String, String> {
        val safeName = fileName.replace(Regex("[^a-zA-Z0-9._-]"), "_")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val resolver = applicationContext.contentResolver
            val values = ContentValues().apply {
                put(MediaStore.Downloads.DISPLAY_NAME, safeName)
                put(MediaStore.Downloads.MIME_TYPE, mimeType)
                put(MediaStore.Downloads.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS)
                put(MediaStore.Downloads.IS_PENDING, 1)
            }
            val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            val uri = resolver.insert(collection, values)
                ?: throw IllegalStateException("Could not create entry in Downloads.")
            resolver.openOutputStream(uri)?.use { stream ->
                stream.write(bytes)
                stream.flush()
            } ?: throw IllegalStateException("Could not write invoice file.")

            values.clear()
            values.put(MediaStore.Downloads.IS_PENDING, 0)
            resolver.update(uri, values, null, null)

            return mapOf(
                "uri" to uri.toString(),
                "displayName" to safeName,
                "savedPath" to "Downloads/$safeName",
            )
        }

        @Suppress("DEPRECATION")
        val dir = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        if (!dir.exists()) dir.mkdirs()
        val file = File(dir, safeName)
        FileOutputStream(file).use { stream ->
            stream.write(bytes)
            stream.flush()
        }
        MediaScannerConnection.scanFile(
            applicationContext,
            arrayOf(file.absolutePath),
            arrayOf(mimeType),
            null,
        )
        return mapOf(
            "uri" to Uri.fromFile(file).toString(),
            "displayName" to safeName,
            "savedPath" to file.absolutePath,
        )
    }

    private fun openDownloadedFile(uriString: String, mimeType: String): Boolean {
        val uri = Uri.parse(uriString)
        val viewIntent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mimeType)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return try {
            startActivity(viewIntent)
            true
        } catch (_: Exception) {
            val downloadsIntent = Intent(DownloadManager.ACTION_VIEW_DOWNLOADS).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            try {
                startActivity(downloadsIntent)
                true
            } catch (_: Exception) {
                false
            }
        }
    }
}
