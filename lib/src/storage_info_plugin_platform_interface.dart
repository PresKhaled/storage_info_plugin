import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import '../storage_info_plugin.dart';
import 'storage_info_plugin_method_channel.dart';

/// The platform interface for the StorageInfo plugin.
abstract class StorageInfoPlatform extends PlatformInterface {
  /// Constructs a StorageInfoPlatform.
  StorageInfoPlatform() : super(token: _token);

  static final Object _token = Object();

  static StorageInfoPlatform _instance = (MethodChannelStorageInfo() as StorageInfoPlatform);

  /// The default instance of [StorageInfoPlatform] to use.
  static StorageInfoPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own platform-specific class that extends [StorageInfoPlatform] when
  /// they register themselves.
  static set instance(StorageInfoPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// Returns the platform version.
  Future<String?> getPlatformVersion() {
    throw UnimplementedError('getPlatformVersion() has not been implemented.');
  }

  /// Returns a list of [StorageInfo] objects representing the storage volumes.
  Future<List<StorageInfo>> getStorageInfo() {
    throw UnimplementedError('getStorageInfo() has not been implemented.');
  }
}
