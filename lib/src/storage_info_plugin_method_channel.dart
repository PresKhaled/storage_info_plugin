import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../storage_info.dart';
import 'storage_info_plugin_platform_interface.dart';

/// An implementation of [StorageInfoPlatform] that uses method channels.
class MethodChannelStorageInfo extends StorageInfoPlatform {
  /// The method channel used to communicate with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('storage_info_plugin');

  @override
  Future<String?> getPlatformVersion() async {
    /// Invokes the `getPlatformVersion` method on the method channel.
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<List<StorageInfo>> getStorageInfo() async {
    try {
      /// Invokes the `getStorageInfo` method on the method channel and maps the results to a list of [StorageInfo] objects.
      final List<dynamic> result = await methodChannel.invokeMethod('getStorageInfo');
      return result.map((item) => StorageInfo.fromMap(item)).toList();
    } on PlatformException catch (e) {
      /// Throws an exception if getting storage info fails.
      throw Exception('Failed to get storage info: ${e.message}');
    }
  }
}
