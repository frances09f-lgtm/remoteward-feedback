package com.ambi.remoteward_feedback

import android.content.ContentValues
import android.media.MediaScannerConnection
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream

/**
 * Hosts the Flutter engine and the one native capability the brief asks for:
 * writing media and the CSV export into the public Downloads collection.
 *
 * The activity is a FlutterFragmentActivity because local_auth's biometric
 * prompt needs a fragment host.
 *
 * On Android 10 and newer the file goes through MediaStore, which needs no
 * storage permission at all. Older releases fall back to the legacy Downloads
 * directory plus a media scan.
 */
class MainActivity : FlutterFragmentActivity() {

    private val channelName = "com.ambi.remoteward_feedback/media_store"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "saveFile") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val path = call.argument<String>("path")
                if (path.isNullOrBlank()) {
                    result.error("bad_args", "A source path is required", null)
                    return@setMethodCallHandler
                }
                val source = File(path)
                if (!source.exists()) {
                    result.error("missing_file", "File not found: $path", null)
                    return@setMethodCallHandler
                }
                val fileName = call.argument<String>("fileName") ?: source.name
                val mimeType = call.argument<String>("mimeType") ?: "application/octet-stream"
                val relativeDir = call.argument<String>("relativeDir") ?: "RemoteWard Feedback"
                try {
                    val location = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        saveWithMediaStore(source, fileName, mimeType, relativeDir)
                    } else {
                        saveLegacy(source, fileName, relativeDir)
                    }
                    result.success(location)
                } catch (error: Exception) {
                    result.error("save_failed", error.message ?: "Could not save the file", null)
                }
            }
    }

    private fun saveWithMediaStore(
        source: File,
        fileName: String,
        mimeType: String,
        relativeDir: String,
    ): String {
        val resolver = applicationContext.contentResolver
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            put(
                MediaStore.MediaColumns.RELATIVE_PATH,
                "${Environment.DIRECTORY_DOWNLOADS}/$relativeDir",
            )
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val collection = MediaStore.Downloads.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri: Uri = resolver.insert(collection, values)
            ?: throw IllegalStateException("MediaStore rejected the file")
        resolver.openOutputStream(uri)?.use { output ->
            FileInputStream(source).use { input -> input.copyTo(output) }
        } ?: throw IllegalStateException("Could not write to $uri")
        values.clear()
        values.put(MediaStore.MediaColumns.IS_PENDING, 0)
        resolver.update(uri, values, null, null)
        return "Downloads/$relativeDir/$fileName"
    }

    private fun saveLegacy(source: File, fileName: String, relativeDir: String): String {
        val downloads = Environment.getExternalStoragePublicDirectory(Environment.DIRECTORY_DOWNLOADS)
        val directory = File(downloads, relativeDir)
        if (!directory.exists()) {
            directory.mkdirs()
        }
        val target = File(directory, fileName)
        FileInputStream(source).use { input ->
            FileOutputStream(target).use { output -> input.copyTo(output) }
        }
        MediaScannerConnection.scanFile(applicationContext, arrayOf(target.absolutePath), null, null)
        return target.absolutePath
    }
}
