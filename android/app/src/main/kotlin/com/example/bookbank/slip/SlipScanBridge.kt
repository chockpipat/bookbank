package com.example.bookbank.slip

import android.Manifest
import android.content.ContentUris
import android.content.Context
import android.content.pm.PackageManager
import android.database.ContentObserver
import android.database.Cursor
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.exifinterface.media.ExifInterface
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class SlipScanBridge(
    private val activity: FlutterActivity,
    flutterEngine: FlutterEngine,
) {
    private val context: Context = activity.applicationContext
    private val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
    private val methodChannel = MethodChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        METHOD_CHANNEL,
    )
    private val eventChannel = EventChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        EVENT_CHANNEL,
    )

    private var eventSink: EventChannel.EventSink? = null
    private var contentObserver: ContentObserver? = null
    private var pendingPermissionResult: MethodChannel.Result? = null

    init {
        methodChannel.setMethodCallHandler(::handleMethodCall)
        eventChannel.setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }

                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            },
        )
        cleanOldStagedImages()
    }

    fun startObserving() {
        if (contentObserver != null || !hasMediaPermission()) return
        val observer = object : ContentObserver(Handler(Looper.getMainLooper())) {
            override fun onChange(selfChange: Boolean) {
                eventSink?.success(mapOf("type" to "images_changed"))
            }
        }
        contentObserver = observer
        context.contentResolver.registerContentObserver(
            imageContentUri(),
            true,
            observer,
        )
    }

    fun stopObserving() {
        contentObserver?.let {
            context.contentResolver.unregisterContentObserver(it)
        }
        contentObserver = null
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        grantResults: IntArray,
    ) {
        if (requestCode != REQUEST_PERMISSION) return
        val result = pendingPermissionResult ?: return
        pendingPermissionResult = null
        result.success(permissionStatusMap())
    }

    private fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "getPermissionStatus" -> result.success(permissionStatusMap())
                "requestPermission" -> requestPermission(result)
                "getScanState" -> result.success(scanStateMap())
                "initializeScanner" -> result.success(initializeScanner())
                "fetchNewImages" -> {
                    val limit = call.argument<Number>("limit")?.toInt() ?: DEFAULT_SCAN_LIMIT
                    result.success(fetchNewImages(limit.coerceIn(1, MAX_SCAN_LIMIT)))
                }
                "fetchImages" -> {
                    val limit = call.argument<Number>("limit")?.toInt() ?: DEFAULT_SCAN_LIMIT
                    val beforeId = call.argument<Number>("beforeId")?.toLong() ?: -1L
                    result.success(fetchImagesPage(limit.coerceIn(1, MAX_SCAN_LIMIT), beforeId))
                }
                "commitScan" -> {
                    commitScan(
                        generation = call.argument<Number>("generation")?.toLong(),
                        dateAdded = call.argument<Number>("dateAdded")?.toLong(),
                        imageId = call.argument<Number>("lastImageId")?.toLong(),
                    )
                    result.success(scanStateMap())
                }
                "stageImage" -> {
                    val uri = call.argument<String>("uri")
                        ?: throw IllegalArgumentException("uri is required")
                    result.success(stageImage(uri))
                }
                else -> result.notImplemented()
            }
        } catch (error: Exception) {
            result.error("slip_scan_failed", error.message, error.stackTraceToString())
        }
    }

    private fun requestPermission(result: MethodChannel.Result) {
        if (hasMediaPermission()) {
            result.success(permissionStatusMap())
            return
        }
        if (pendingPermissionResult != null) {
            result.error("permission_pending", "A permission request is already running", null)
            return
        }
        pendingPermissionResult = result
        ActivityCompat.requestPermissions(
            activity,
            dangerousPermissions(),
            REQUEST_PERMISSION,
        )
    }

    private fun dangerousPermissions(): Array<String> = when {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU ->
            arrayOf(Manifest.permission.READ_MEDIA_IMAGES)
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q ->
            arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE)
        else -> arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE)
    }

    private fun hasMediaPermission(): Boolean {
        return dangerousPermissions().all { permission ->
            ContextCompat.checkSelfPermission(context, permission) ==
                PackageManager.PERMISSION_GRANTED
        } || (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE &&
            ContextCompat.checkSelfPermission(
                context,
                Manifest.permission.READ_MEDIA_VISUAL_USER_SELECTED,
            ) == PackageManager.PERMISSION_GRANTED)
    }

    private fun permissionStatusMap(): Map<String, Any?> {
        val granted = hasMediaPermission()
        val firstPermission = dangerousPermissions().firstOrNull()
        val canAskAgain = firstPermission?.let {
            ActivityCompat.shouldShowRequestPermissionRationale(activity, it)
        } ?: false
        return mapOf(
            "granted" to granted,
            "status" to if (granted) "granted" else "denied",
            "canAskAgain" to canAskAgain,
        )
    }

    private fun imageContentUri(): Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
    } else {
        MediaStore.Images.Media.EXTERNAL_CONTENT_URI
    }

    private fun mediaStoreVersion(): String = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
        MediaStore.getVersion(context, MediaStore.VOLUME_EXTERNAL)
    } else {
        "legacy"
    }

    private fun scanStateMap(): Map<String, Any?> = mapOf(
        "initialized" to prefs.getBoolean(KEY_INITIALIZED, false),
        "lastGeneration" to prefs.getLong(KEY_LAST_GENERATION, 0L),
        "lastDateAdded" to prefs.getLong(KEY_LAST_DATE_ADDED, 0L),
        "lastImageId" to prefs.getLong(KEY_LAST_IMAGE_ID, -1L),
        "mediaStoreVersion" to prefs.getString(KEY_MEDIA_STORE_VERSION, null),
        "lastScanAt" to prefs.getLong(KEY_LAST_SCAN_AT, 0L),
        "permission" to permissionStatusMap(),
    )

    private fun initializeScanner(): Map<String, Any?> {
        if (!prefs.getBoolean(KEY_INITIALIZED, false)) {
            val latest = latestCheckpoint()
            commitCheckpoint(latest.generation, latest.dateAdded, imageId = latest.imageId)
            prefs.edit().putBoolean(KEY_INITIALIZED, true).apply()
        }
        return scanStateMap()
    }

    private fun fetchNewImages(limit: Int): Map<String, Any?> {
        val version = mediaStoreVersion()
        val storedVersion = prefs.getString(KEY_MEDIA_STORE_VERSION, null)
        if (storedVersion != null && storedVersion != version) {
            val latest = latestCheckpoint()
            commitCheckpoint(latest.generation, latest.dateAdded, version, latest.imageId)
            return mapOf(
                "images" to emptyList<Map<String, Any?>>(),
                "reset" to true,
                "latestGeneration" to latest.generation,
                "latestDateAdded" to latest.dateAdded,
                "lastImageId" to latest.imageId,
            )
        }

        if (!prefs.getBoolean(KEY_INITIALIZED, false)) {
            val latest = latestCheckpoint()
            commitCheckpoint(latest.generation, latest.dateAdded, version, latest.imageId)
            prefs.edit().putBoolean(KEY_INITIALIZED, true).apply()
            return mapOf(
                "images" to emptyList<Map<String, Any?>>(),
                "reset" to false,
                "initialized" to true,
                "latestGeneration" to latest.generation,
                "latestDateAdded" to latest.dateAdded,
                "lastImageId" to latest.imageId,
            )
        }

        val useGeneration = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
        val selection = buildSelection(useGeneration)
        val selectionArgs = buildSelectionArgs(useGeneration)
        val sortOrder = if (useGeneration) {
            "${MediaStore.MediaColumns.GENERATION_ADDED} ASC, ${MediaStore.Images.Media._ID} ASC"
        } else {
            "${MediaStore.Images.Media.DATE_ADDED} ASC, ${MediaStore.Images.Media._ID} ASC"
        }

        val images = mutableListOf<Map<String, Any?>>()
        var maxGeneration = prefs.getLong(KEY_LAST_GENERATION, 0L)
        var maxDateAdded = prefs.getLong(KEY_LAST_DATE_ADDED, 0L)
        var lastImageId = prefs.getLong(KEY_LAST_IMAGE_ID, -1L)

        context.contentResolver.query(
            imageContentUri(),
            projection(),
            selection,
            selectionArgs,
            sortOrder,
        )?.use { cursor ->
            while (cursor.moveToNext() && images.size < limit) {
                val image = imageFromCursor(cursor)
                images.add(image)
                maxGeneration = maxOf(maxGeneration, image["generationAdded"] as? Long ?: 0L)
                maxDateAdded = maxOf(maxDateAdded, image["dateAdded"] as? Long ?: 0L)
                lastImageId = image["id"] as? Long ?: lastImageId
            }
        }

        return mapOf(
            "images" to images,
            "reset" to false,
            "maxGeneration" to maxGeneration,
            "maxDateAdded" to maxDateAdded,
            "lastImageId" to lastImageId,
            "mediaStoreVersion" to version,
        )
    }

    private fun fetchImagesPage(limit: Int, beforeId: Long): Map<String, Any?> {
        val clauses = mutableListOf<String>()
        val args = mutableListOf<String>()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            clauses += "${MediaStore.MediaColumns.IS_PENDING} = 0"
        }
        if (beforeId >= 0) {
            clauses += "${MediaStore.Images.Media._ID} < ?"
            args += beforeId.toString()
        }
        val selection = clauses.joinToString(" AND ").ifEmpty { null }
        val selectionArgs = if (args.isEmpty()) null else args.toTypedArray()
        val sortOrder = "${MediaStore.Images.Media._ID} DESC"

        val images = mutableListOf<Map<String, Any?>>()
        var lastId = beforeId
        context.contentResolver.query(
            imageContentUri(),
            projection(),
            selection,
            selectionArgs,
            sortOrder,
        )?.use { cursor ->
            while (cursor.moveToNext() && images.size < limit) {
                val image = imageFromCursor(cursor)
                images.add(image)
                lastId = image["id"] as? Long ?: lastId
            }
        }

        return mapOf(
            "images" to images,
            "lastId" to lastId,
            "hasMore" to (images.size >= limit),
        )
    }

    private fun buildSelection(useGeneration: Boolean): String {
        // Include rows sharing the checkpoint generation/date but with a
        // higher _ID, so a batch cut off mid-generation does not skip
        // the remaining images of that generation.
        val column = if (useGeneration) {
            MediaStore.MediaColumns.GENERATION_ADDED
        } else {
            MediaStore.Images.Media.DATE_ADDED
        }
        val base = "($column > ? OR ($column = ? AND ${MediaStore.Images.Media._ID} > ?))"
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            "($base) AND ${MediaStore.MediaColumns.IS_PENDING} = 0"
        } else {
            base
        }
    }

    private fun buildSelectionArgs(useGeneration: Boolean): Array<String> {
        val checkpoint = if (useGeneration) {
            prefs.getLong(KEY_LAST_GENERATION, 0L)
        } else {
            prefs.getLong(KEY_LAST_DATE_ADDED, 0L)
        }
        return arrayOf(
            checkpoint.toString(),
            checkpoint.toString(),
            prefs.getLong(KEY_LAST_IMAGE_ID, -1L).toString(),
        )
    }

    private fun projection(): Array<String> {
        val columns = mutableListOf(
            MediaStore.Images.Media._ID,
            MediaStore.Images.Media.DISPLAY_NAME,
            MediaStore.Images.Media.MIME_TYPE,
            MediaStore.Images.Media.DATE_ADDED,
            MediaStore.Images.Media.DATE_TAKEN,
            MediaStore.Images.Media.WIDTH,
            MediaStore.Images.Media.HEIGHT,
            MediaStore.Images.Media.SIZE,
            MediaStore.Images.Media.ORIENTATION,
        )
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            columns += MediaStore.MediaColumns.RELATIVE_PATH
            columns += MediaStore.MediaColumns.IS_PENDING
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            columns += MediaStore.MediaColumns.GENERATION_ADDED
        }
        return columns.toTypedArray()
    }

    private fun imageFromCursor(cursor: Cursor): Map<String, Any?> {
        val id = cursor.getLong(cursor.getColumnIndexOrThrow(MediaStore.Images.Media._ID))
        val uri = ContentUris.withAppendedId(imageContentUri(), id)
        return mapOf(
            "id" to id,
            "uri" to uri.toString(),
            "displayName" to cursor.getStringOrNull(MediaStore.Images.Media.DISPLAY_NAME),
            "mimeType" to cursor.getStringOrNull(MediaStore.Images.Media.MIME_TYPE),
            "dateAdded" to cursor.getLongOrNull(MediaStore.Images.Media.DATE_ADDED),
            "dateTaken" to cursor.getLongOrNull(MediaStore.Images.Media.DATE_TAKEN),
            "width" to cursor.getIntOrNull(MediaStore.Images.Media.WIDTH),
            "height" to cursor.getIntOrNull(MediaStore.Images.Media.HEIGHT),
            "size" to cursor.getLongOrNull(MediaStore.Images.Media.SIZE),
            "orientation" to cursor.getIntOrNull(MediaStore.Images.Media.ORIENTATION),
            "relativePath" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                cursor.getStringOrNull(MediaStore.MediaColumns.RELATIVE_PATH)
            } else {
                null
            },
            "generationAdded" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                cursor.getLongOrNull(MediaStore.MediaColumns.GENERATION_ADDED)
            } else {
                null
            },
        )
    }

    private fun Cursor.getStringOrNull(columnName: String): String? {
        val index = getColumnIndex(columnName)
        return if (index >= 0 && !isNull(index)) getString(index) else null
    }

    private fun Cursor.getLongOrNull(columnName: String): Long? {
        val index = getColumnIndex(columnName)
        return if (index >= 0 && !isNull(index)) getLong(index) else null
    }

    private fun Cursor.getIntOrNull(columnName: String): Int? {
        val index = getColumnIndex(columnName)
        return if (index >= 0 && !isNull(index)) getInt(index) else null
    }

    private data class Checkpoint(
        val generation: Long,
        val dateAdded: Long,
        val imageId: Long,
    )

    private fun latestCheckpoint(): Checkpoint {
        var latestGeneration = 0L
        var latestDateAdded = 0L
        var latestImageId = -1L
        val useGeneration = Build.VERSION.SDK_INT >= Build.VERSION_CODES.R
        val sortOrder = if (useGeneration) {
            "${MediaStore.MediaColumns.GENERATION_ADDED} DESC, ${MediaStore.Images.Media._ID} DESC"
        } else {
            "${MediaStore.Images.Media.DATE_ADDED} DESC, ${MediaStore.Images.Media._ID} DESC"
        }
        context.contentResolver.query(
            imageContentUri(),
            arrayOf(
                MediaStore.Images.Media._ID,
                MediaStore.Images.Media.DATE_ADDED,
                *if (useGeneration) arrayOf(MediaStore.MediaColumns.GENERATION_ADDED) else emptyArray(),
            ),
            null,
            null,
            sortOrder,
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                latestImageId = cursor.getLongOrNull(MediaStore.Images.Media._ID) ?: -1L
                latestDateAdded = cursor.getLongOrNull(MediaStore.Images.Media.DATE_ADDED) ?: 0L
                latestGeneration = if (useGeneration) {
                    cursor.getLongOrNull(MediaStore.MediaColumns.GENERATION_ADDED) ?: 0L
                } else {
                    latestDateAdded
                }
            }
        }
        return Checkpoint(latestGeneration, latestDateAdded, latestImageId)
    }

    private fun commitScan(
        generation: Long?,
        dateAdded: Long?,
        imageId: Long?,
    ) {
        commitCheckpoint(
            generation = generation ?: prefs.getLong(KEY_LAST_GENERATION, 0L),
            dateAdded = dateAdded ?: prefs.getLong(KEY_LAST_DATE_ADDED, 0L),
            imageId = imageId ?: prefs.getLong(KEY_LAST_IMAGE_ID, -1L),
        )
        prefs.edit().putLong(KEY_LAST_SCAN_AT, System.currentTimeMillis() / 1000).apply()
    }

    private fun commitCheckpoint(
        generation: Long,
        dateAdded: Long,
        version: String? = null,
        imageId: Long = prefs.getLong(KEY_LAST_IMAGE_ID, -1L),
    ) {
        prefs.edit()
            .putLong(KEY_LAST_GENERATION, generation)
            .putLong(KEY_LAST_DATE_ADDED, dateAdded)
            .putLong(KEY_LAST_IMAGE_ID, imageId)
            .putString(KEY_MEDIA_STORE_VERSION, version ?: mediaStoreVersion())
            .apply()
    }

    private fun stageImage(uriString: String): Map<String, Any?> {
        val uri = Uri.parse(uriString)
        val input = context.contentResolver.openInputStream(uri)
            ?: throw IllegalArgumentException("Cannot open image: $uriString")

        val exif = try {
            ExifInterface(input)
        } finally {
            input.close()
        }

        val boundsOptions = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        context.contentResolver.openInputStream(uri)?.use { stream ->
            BitmapFactory.decodeStream(stream, null, boundsOptions)
        }

        if (boundsOptions.outWidth <= 0 || boundsOptions.outHeight <= 0) {
            throw IllegalArgumentException("Image could not be decoded: $uriString")
        }

        var sampleSize = 1
        while (
            boundsOptions.outWidth / (sampleSize * 2) >= MAX_IMAGE_DIMENSION ||
            boundsOptions.outHeight / (sampleSize * 2) >= MAX_IMAGE_DIMENSION
        ) {
            sampleSize *= 2
        }

        val decodeOptions = BitmapFactory.Options().apply {
            inSampleSize = sampleSize
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        val bitmap = context.contentResolver.openInputStream(uri)?.use { stream ->
            BitmapFactory.decodeStream(stream, null, decodeOptions)
        } ?: throw IllegalArgumentException("Image could not be decoded: $uriString")

        val oriented = applyExifOrientation(bitmap, exif)
        val outputWidth = oriented.width
        val outputHeight = oriented.height
        val outputDir = File(context.cacheDir, STAGED_DIR).apply { mkdirs() }
        val outputFile = File(outputDir, "slip_${System.currentTimeMillis()}_${System.nanoTime()}.jpg")
        FileOutputStream(outputFile).use { stream ->
            oriented.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, stream)
        }
        if (oriented !== bitmap) bitmap.recycle()
        oriented.recycle()

        return mapOf(
            "path" to outputFile.absolutePath,
            "width" to outputWidth,
            "height" to outputHeight,
        )
    }

    private fun applyExifOrientation(bitmap: Bitmap, exif: ExifInterface): Bitmap {
        val matrix = Matrix()
        when (
            exif.getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        ) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.postRotate(90f)
                matrix.postScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.postRotate(270f)
                matrix.postScale(-1f, 1f)
            }
            else -> return bitmap
        }
        return Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height, matrix, true)
    }

    private fun cleanOldStagedImages() {
        val dir = File(context.cacheDir, STAGED_DIR)
        if (!dir.exists()) return
        val cutoff = System.currentTimeMillis() - STAGED_MAX_AGE_MS
        dir.listFiles()?.forEach { file ->
            if (file.lastModified() < cutoff) file.delete()
        }
    }

    private companion object {
        const val METHOD_CHANNEL = "Tangrao/slip_scan"
        const val EVENT_CHANNEL = "Tangrao/slip_scan/events"
        const val PREFS_NAME = "slip_scan_prefs"
        const val REQUEST_PERMISSION = 4101
        const val DEFAULT_SCAN_LIMIT = 20
        const val MAX_SCAN_LIMIT = 50
        const val MAX_IMAGE_DIMENSION = 1400
        const val JPEG_QUALITY = 85
        const val STAGED_DIR = "slip_scan"
        const val STAGED_MAX_AGE_MS = 24L * 60L * 60L * 1000L
        const val KEY_INITIALIZED = "initialized"
        const val KEY_LAST_GENERATION = "last_generation"
        const val KEY_LAST_DATE_ADDED = "last_date_added"
        const val KEY_LAST_IMAGE_ID = "last_image_id"
        const val KEY_MEDIA_STORE_VERSION = "media_store_version"
        const val KEY_LAST_SCAN_AT = "last_scan_at"
    }
}
