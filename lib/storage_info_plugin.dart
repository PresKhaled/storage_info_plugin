import 'dart:async';
import 'package:flutter/services.dart';

class StorageInfo {
  final String path;
  final String type;
  final int totalSpace;
  final int usedSpace;
  final int freeSpace;

  StorageInfo({
    required this.path,
    required this.type,
    required this.totalSpace,
    required this.usedSpace,
    required this.freeSpace,
  });

  factory StorageInfo.fromMap(Map<dynamic, dynamic> map) {
    return StorageInfo(
      path: map['path'] as String,
      type: map['type'] as String,
      totalSpace: map['totalSpace'] as int,
      usedSpace: map['usedSpace'] as int,
      freeSpace: map['freeSpace'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'path': path,
      'type': type,
      'totalSpace': totalSpace,
      'usedSpace': usedSpace,
      'freeSpace': freeSpace,
    };
  }

  double get totalSpaceGB => totalSpace / (1024 * 1024 * 1024);
  double get usedSpaceGB => usedSpace / (1024 * 1024 * 1024);
  double get freeSpaceGB => freeSpace / (1024 * 1024 * 1024);
  double get usedPercentage => (usedSpace / totalSpace) * 100;
}

class StorageInfoPlugin {
  static const MethodChannel _channel = MethodChannel('storage_info_plugin');

  static Future<List<StorageInfo>> getStorageInfo() async {
    try {
      final List<dynamic> result = await _channel.invokeMethod('getStorageInfo');
      return result.map((item) => StorageInfo.fromMap(item)).toList();
    } on PlatformException catch (e) {
      throw Exception('Failed to get storage info: ${e.message}');
    }
  }
}
