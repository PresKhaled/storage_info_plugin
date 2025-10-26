import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:storage_info_plugin/src/storage_info_plugin_platform_interface.dart';
import 'package:storage_info_plugin/src/storage_info_plugin_method_channel.dart';
import 'package:storage_info_plugin/storage_info.dart';

class MockStorageInfoPlatform extends StorageInfoPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> getPlatformVersion() async => 'Mock Platform';

  @override
  Future<List<StorageInfo>> getStorageInfo() async {
    return [StorageInfo(path: '/mock/path', type: 'mock', totalSpace: 100000000000, usedSpace: 50000000000, freeSpace: 50000000000)];
  }
}

void main() {
  group('StorageInfoPlatform', () {
    test('default instance is MethodChannelStorageInfo', () {
      expect(StorageInfoPlatform.instance, isA<MethodChannelStorageInfo>());
    });

    test('can set custom platform instance', () {
      final mockPlatform = MockStorageInfoPlatform();
      StorageInfoPlatform.instance = mockPlatform;

      expect(StorageInfoPlatform.instance, mockPlatform);
      expect(StorageInfoPlatform.instance, isA<MockStorageInfoPlatform>());
    });

    test('getPlatformVersion throws UnimplementedError by default', () {
      final platform = _UnimplementedStorageInfoPlatform();

      expect(() => platform.getPlatformVersion(), throwsUnimplementedError);
    });

    test('getStorageInfo throws UnimplementedError by default', () {
      final platform = _UnimplementedStorageInfoPlatform();

      expect(() => platform.getStorageInfo(), throwsUnimplementedError);
    });

    test('mock platform returns expected values', () async {
      final mockPlatform = MockStorageInfoPlatform();
      StorageInfoPlatform.instance = mockPlatform;

      final version = await StorageInfoPlatform.instance.getPlatformVersion();
      expect(version, 'Mock Platform');

      final storages = await StorageInfoPlatform.instance.getStorageInfo();
      expect(storages.length, 1);
      expect(storages[0].path, '/mock/path');
      expect(storages[0].type, 'mock');
    });

    test('platform instance can be set with valid implementation', () {
      final mockPlatform = MockStorageInfoPlatform();
      final originalInstance = StorageInfoPlatform.instance;

      expect(() {
        StorageInfoPlatform.instance = mockPlatform;
      }, returnsNormally);

      expect(StorageInfoPlatform.instance, mockPlatform);

      StorageInfoPlatform.instance = originalInstance;
    });

    test('can restore default instance', () {
      final mockPlatform = MockStorageInfoPlatform();
      StorageInfoPlatform.instance = mockPlatform;

      StorageInfoPlatform.instance = MethodChannelStorageInfo();

      expect(StorageInfoPlatform.instance, isA<MethodChannelStorageInfo>());
    });
  });
}

class _UnimplementedStorageInfoPlatform extends StorageInfoPlatform {}
