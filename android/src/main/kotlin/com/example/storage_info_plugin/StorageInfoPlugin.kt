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

class StorageInfoPlugin : FlutterPlugin, MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "storage_info_plugin")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        if (call.method == "getStorageInfo") {
            try {
                val storageList = getStorageInfo()
                result.success(storageList)
            } catch (e: Exception) {
                result.error("STORAGE_ERROR", e.message, null)
            }
        } else {
            result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    private fun getStorageInfo(): List<Map<String, Any>> {
        val storageList = mutableListOf<Map<String, Any>>()
        val addedPaths = mutableSetOf<String>()

        try {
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

            val internalStorage = getInternalStorageInfo()
            if (internalStorage != null) {
                val path = internalStorage["path"] as String
                if (!addedPaths.contains(path)) {
                    storageList.add(internalStorage)
                    addedPaths.add(path)
                }
            }

            val externalStorage = getExternalStorageInfo()
            if (externalStorage != null) {
                val path = externalStorage["path"] as String
                if (!addedPaths.contains(path)) {
                    storageList.add(externalStorage)
                    addedPaths.add(path)
                }
            }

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

    private fun getVolumeInfo(volume: StorageVolume): Map<String, Any>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return null

        return try {
            var path: String? = null
            var volumeState = "unknown"

            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    val directory = volume.directory
                    path = directory?.absolutePath
                } else {
                    val getPathMethod = StorageVolume::class.java.getMethod("getPath")
                    path = getPathMethod.invoke(volume) as? String
                }

                val getStateMethod = StorageVolume::class.java.getMethod("getState")
                volumeState = getStateMethod.invoke(volume) as? String ?: "unknown"
            } catch (e: Exception) {
                e.printStackTrace()
            }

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
