import 'src/storage_info_plugin_platform_interface.dart';

/// Represents information about a storage volume, including its path, type, and space details.
class StorageInfo {
  /// The path of the storage volume.
  final String path;

  /// The type of the storage volume (e.g., "internal", "external").
  final String type;

  /// The total space available on the storage volume in bytes.
  final int totalSpace;

  /// The used space on the storage volume in bytes.
  final int usedSpace;

  /// The free space available on the storage volume in bytes.
  final int freeSpace;

  /// Creates a [StorageInfo] instance with the specified storage details.
  StorageInfo({required this.path, required this.type, required this.totalSpace, required this.usedSpace, required this.freeSpace});

  /// Creates a [StorageInfo] instance from a map.
  factory StorageInfo.fromMap(Map<dynamic, dynamic> map) {
    return StorageInfo(path: map['path'] as String, type: map['type'] as String, totalSpace: map['totalSpace'] as int, usedSpace: map['usedSpace'] as int, freeSpace: map['freeSpace'] as int);
  }

  /// Converts this [StorageInfo] instance to a map.
  Map<String, dynamic> toMap() {
    return {'path': path, 'type': type, 'totalSpace': totalSpace, 'usedSpace': usedSpace, 'freeSpace': freeSpace};
  }

  /// Returns the total space in gigabytes.
  double get totalSpaceGB => totalSpace / (1024 * 1024 * 1024);

  /// Returns the used space in gigabytes.
  double get usedSpaceGB => usedSpace / (1024 * 1024 * 1024);

  /// Returns the free space in gigabytes.
  double get freeSpaceGB => freeSpace / (1024 * 1024 * 1024);

  /// Returns the percentage of used space.
  double get usedPercentage => (usedSpace / totalSpace) * 100;

  @override
  String toString() {
    return 'StorageInfo(path: $path, type: $type, total: ${totalSpaceGB.toStringAsFixed(2)}GB, used: ${usedSpaceGB.toStringAsFixed(2)}GB, free: ${freeSpaceGB.toStringAsFixed(2)}GB)';
  }
}

/// Provides methods to retrieve storage information and platform version.
class StorageInfoPlugin {
  /// Retrieves a list of [StorageInfo] for all storage volumes.
  static Future<List<StorageInfo>> getStorageInfo() {
    return StorageInfoPlatform.instance.getStorageInfo();
  }

  /// Retrieves the platform version.
  static Future<String?> getPlatformVersion() {
    return StorageInfoPlatform.instance.getPlatformVersion();
  }
}
