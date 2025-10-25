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

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val storageManager = context.getSystemService(Context.STORAGE_SERVICE) as StorageManager
            val storageVolumes = storageManager.storageVolumes

            for (volume in storageVolumes) {
                val volumeInfo = getVolumeInfo(volume, storageManager)
                volumeInfo?.let { storageList.add(it) }
            }
        } else {
            val internalStorage = getInternalStorageInfo()
            internalStorage?.let { storageList.add(it) }

            val externalStorages = getExternalStoragesLegacy()
            storageList.addAll(externalStorages)
        }

        return storageList
    }

    private fun getVolumeInfo(volume: StorageVolume, storageManager: StorageManager): Map<String, Any>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) return null

        return try {
            val getPathMethod = StorageVolume::class.java.getMethod("getPath")
            val path = getPathMethod.invoke(volume) as? String ?: return null

            val file = File(path)
            if (!file.exists() || !file.canRead()) return null

            val stat = StatFs(path)
            val blockSize = stat.blockSizeLong
            val totalBlocks = stat.blockCountLong
            val availableBlocks = stat.availableBlocksLong

            val totalSpace = totalBlocks * blockSize
            val freeSpace = availableBlocks * blockSize
            val usedSpace = totalSpace - freeSpace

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
            null
        }
    }

    private fun getInternalStorageInfo(): Map<String, Any>? {
        return try {
            val path = Environment.getDataDirectory().absolutePath
            val stat = StatFs(path)
            val blockSize = stat.blockSizeLong
            val totalBlocks = stat.blockCountLong
            val availableBlocks = stat.availableBlocksLong

            val totalSpace = totalBlocks * blockSize
            val freeSpace = availableBlocks * blockSize
            val usedSpace = totalSpace - freeSpace

            mapOf(
                "path" to path,
                "type" to "internal",
                "totalSpace" to totalSpace,
                "usedSpace" to usedSpace,
                "freeSpace" to freeSpace
            )
        } catch (e: Exception) {
            null
        }
    }

    private fun getExternalStoragesLegacy(): List<Map<String, Any>> {
        val storageList = mutableListOf<Map<String, Any>>()

        val externalStorageState = Environment.getExternalStorageState()
        if (externalStorageState == Environment.MEDIA_MOUNTED) {
            val externalPath = Environment.getExternalStorageDirectory().absolutePath
            try {
                val stat = StatFs(externalPath)
                val blockSize = stat.blockSizeLong
                val totalBlocks = stat.blockCountLong
                val availableBlocks = stat.availableBlocksLong

                val totalSpace = totalBlocks * blockSize
                val freeSpace = availableBlocks * blockSize
                val usedSpace = totalSpace - freeSpace

                storageList.add(
                    mapOf(
                        "path" to externalPath,
                        "type" to "external",
                        "totalSpace" to totalSpace,
                        "usedSpace" to usedSpace,
                        "freeSpace" to freeSpace
                    )
                )
            } catch (e: Exception) {
            }
        }

        val possiblePaths = arrayOf(
            "/storage/sdcard1",
            "/storage/extSdCard",
            "/storage/sdcard0/external_sdcard",
            "/mnt/extSdCard",
            "/mnt/sdcard/external_sd",
            "/storage/external_SD"
        )

        for (path in possiblePaths) {
            val file = File(path)
            if (file.exists() && file.canRead()) {
                try {
                    val stat = StatFs(path)
                    val blockSize = stat.blockSizeLong
                    val totalBlocks = stat.blockCountLong
                    val availableBlocks = stat.availableBlocksLong

                    val totalSpace = totalBlocks * blockSize
                    val freeSpace = availableBlocks * blockSize
                    val usedSpace = totalSpace - freeSpace

                    if (totalSpace > 0) {
                        storageList.add(
                            mapOf(
                                "path" to path,
                                "type" to "sd_card",
                                "totalSpace" to totalSpace,
                                "usedSpace" to usedSpace,
                                "freeSpace" to freeSpace
                            )
                        )
                    }
                } catch (e: Exception) {
                }
            }
        }

        return storageList
    }
}