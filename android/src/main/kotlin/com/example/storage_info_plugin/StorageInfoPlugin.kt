package com.example.storage_info_plugin

import android.content.Context
import android.os.Build
import android.os.Environment
import android.os.StatFs
import android.os.storage.StorageManager
import android.os.storage.StorageVolume
import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.io.File

/**
 * StorageInfoPlugin is a Flutter plugin that provides information about the device's storage.
 * It interacts with the Android system to retrieve details about internal, external, and removable
 * storage volumes.
 */
class StorageInfoPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    /**
     * Called when the plugin is first attached to a Flutter engine.
     *
     * @param flutterPluginBinding The binding for the plugin.
     */
    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "storage_info_plugin")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    /**
     * Handles method calls from Flutter.
     *
     * @param call The method call from Flutter.
     * @param result The result object to send back to Flutter.
     */
    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "getPlatformVersion" -> {
                result.success("Android ${Build.VERSION.RELEASE}")
            }
            "getStorageInfo" -> {
                try {
                    val storageList = getStorageInfo()
                    result.success(storageList)
                } catch (e: Exception) {
                    result.error("STORAGE_ERROR", e.message, null)
                }
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    /**
     * Called when the plugin is detached from a Flutter engine.
     *
     * @param binding The binding for the plugin.
     */
    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    /**
     * Retrieves a list of storage information for all available storage volumes on the device.
     * This includes internal, external (primary), and potentially removable storage like SD cards or USB drives.
     *
     * @return A list of maps, where each map represents a storage volume with its path, type, total space, used space, and free space.
     */
    private fun getStorageInfo(): List<Map<String, Any>> {
        val storageList = mutableListOf<Map<String, Any>>()
        val addedPaths = mutableSetOf<String>()

        try {
            // For Android Nougat (API 24) and above, use StorageManager to get storage volumes.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                val storageManager = context.getSystemService(Context.STORAGE_SERVICE) as StorageManager
                val storageVolumes = storageManager.storageVolumes

                for (volume in storageVolumes) {
                    try {
                        val volumeInfo = getVolumeInfo(volume)
                        if (volumeInfo != null) {
                            val path = volumeInfo["path"] as String
                            if (!addedPaths.contains(path)) {
                                storageList.add(volumeInfo)
                                addedPaths.add(path)
                            }
                        }
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }
            }

            // Get internal storage information.
            val internalStorage = getInternalStorageInfo()
            if (internalStorage != null) {
                val path = internalStorage["path"] as String
                if (!addedPaths.contains(path)) {
                    storageList.add(internalStorage)
                    addedPaths.add(path)
                }
            }

            // Get external storage information (primary shared storage).
            val externalStorage = getExternalStorageInfo()
            if (externalStorage != null) {
                val path = externalStorage["path"] as String
                if (!addedPaths.contains(path)) {
                    storageList.add(externalStorage)
                    addedPaths.add(path)
                }
            }

            // Get information for external storages using legacy paths (for older Android versions or specific devices).
            val externalStorages = getExternalStoragesLegacy()
            for (storage in externalStorages) {
                val path = storage["path"] as String
                if (!addedPaths.contains(path)) {
                    storageList.add(storage)
                    addedPaths.add(path)
                }
            }

        } catch (e: Exception) {
            e.printStackTrace()
        }

        return storageList
    }

    /**
     * Retrieves detailed information for a specified StorageVolume.
     * This method is primarily used for Android Nougat (API 24) and above.
     *
     * @param volume The StorageVolume object to get information from.
     * @return A map containing the path, type, total space, used space, and free space of the volume,
     * or null if an error occurs or the volume is not mounted.
     */
    private fun getVolumeInfo(volume: StorageVolume): Map<String, Any>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return null

        return try {
            var path: String? = null
            var volumeState = "unknown"

            try {
                // Get the path of the storage volume.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    val directory = volume.directory
                    path = directory?.absolutePath
                } else {
                    val getPathMethod = StorageVolume::class.java.getMethod("getPath")
                    path = getPathMethod.invoke(volume) as? String
                }

                // Get the state of the storage volume.
                val getStateMethod = StorageVolume::class.java.getMethod("getState")
                volumeState = getStateMethod.invoke(volume) as? String ?: "unknown"
            } catch (e: Exception) {
                e.printStackTrace()
            }

            // Only proceed if a valid path is found and the volume is mounted
            if (path == null || volumeState != "mounted") {
                return null
            }

            val file = File(path)
            if (!file.exists()) return null

            val stat = StatFs(path)
            val blockSize = stat.blockSizeLong
            val totalBlocks = stat.blockCountLong
            val availableBlocks = stat.availableBlocksLong

            val totalSpace = totalBlocks * blockSize
            val freeSpace = availableBlocks * blockSize
            val usedSpace = totalSpace - freeSpace

            if (totalSpace <= 0) return null

            // Determine the type of storage volume.
            val type = when {
                volume.isPrimary -> "internal"
                volume.isRemovable -> "sd_card"
                else -> "usb"
            }

            mapOf(
                "path" to path,
                "type" to type,
                "totalSpace" to totalSpace,
                "usedSpace" to usedSpace,
                "freeSpace" to freeSpace
            )
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    /**
     * Retrieves information about the device's internal storage.
     *
     * @return A map containing the path, type, total space, used space, and free space of the internal storage,
     * or null if an error occurs.
     */
    private fun getInternalStorageInfo(): Map<String, Any>? {
        return try {
            val path = Environment.getDataDirectory().absolutePath
            val file = File(path)

            if (!file.exists()) return null

            val stat = StatFs(path)
            val blockSize = stat.blockSizeLong
            val totalBlocks = stat.blockCountLong
            val availableBlocks = stat.availableBlocksLong

            val totalSpace = totalBlocks * blockSize
            val freeSpace = availableBlocks * blockSize
            val usedSpace = totalSpace - freeSpace

            if (totalSpace <= 0) return null

            mapOf(
                "path" to path,
                "type" to "internal",
                "totalSpace" to totalSpace,
                "usedSpace" to usedSpace,
                "freeSpace" to freeSpace
            )
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    /**
     * Retrieves information about the primary external storage (e.g., /sdcard or /storage/emulated/0).
     *
     * @return A map containing the path, type, total space, used space, and free space of the external storage,
     * or null if an error occurs or the storage is not mounted.
     */
    private fun getExternalStorageInfo(): Map<String, Any>? {
        return try {
            val state = Environment.getExternalStorageState()
            if (state != Environment.MEDIA_MOUNTED && state != Environment.MEDIA_MOUNTED_READ_ONLY) {
                return null
            }

            val path = Environment.getExternalStorageDirectory().absolutePath
            val file = File(path)

            if (!file.exists()) return null

            val stat = StatFs(path)
            val blockSize = stat.blockSizeLong
            val totalBlocks = stat.blockCountLong
            val availableBlocks = stat.availableBlocksLong

            val totalSpace = totalBlocks * blockSize
            val freeSpace = availableBlocks * blockSize
            val usedSpace = totalSpace - freeSpace

            if (totalSpace <= 0) return null

            mapOf(
                "path" to path,
                "type" to "external",
                "totalSpace" to totalSpace,
                "usedSpace" to usedSpace,
                "freeSpace" to freeSpace
            )
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    /**
     * Attempts to retrieve information for external storage volumes using a predefined list of common legacy paths.
     * This is useful for older Android versions or devices that might not expose all storage via StorageManager.
     *
     * @return A list of maps, where each map represents a detected external storage volume
     * with its path, type, total space, used space, and free space.
     */
    private fun getExternalStoragesLegacy(): List<Map<String, Any>> {
        val storageList = mutableListOf<Map<String, Any>>()

        val possiblePaths = arrayOf(
            "/storage/sdcard1",
            "/storage/extSdCard",
            "/storage/sdcard0/external_sdcard",
            "/mnt/extSdCard",
            "/mnt/sdcard/external_sd",
            "/storage/external_SD",
            "/storage/removable/sdcard1",
            "/storage/usbdisk"
        )

        for (path in possiblePaths) {
            try {
                val file = File(path)
                // Check if the file path exists and is readable.
                if (!file.exists() || !file.canRead()) continue

                val stat = StatFs(path)
                val blockSize = stat.blockSizeLong
                val totalBlocks = stat.blockCountLong
                val availableBlocks = stat.availableBlocksLong

                val totalSpace = totalBlocks * blockSize
                val freeSpace = availableBlocks * blockSize
                val usedSpace = totalSpace - freeSpace

                if (totalSpace > 0) {
                    val type = if (path.contains("usb")) "usb" else "sd_card"
                    storageList.add(
                        mapOf(
                            "path" to path,
                            "type" to type,
                            "totalSpace" to totalSpace,
                            "usedSpace" to usedSpace,
                            "freeSpace" to freeSpace
                        )
                    )
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }

        return storageList
    }
}
