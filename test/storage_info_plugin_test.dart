import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:storage_info_plugin/storage_info.dart';
import 'package:storage_info_plugin/src/storage_info_plugin_platform_interface.dart';

class MockStorageInfoPlatform extends StorageInfoPlatform with MockPlatformInterfaceMixin {
  final List<StorageInfo> _mockStorages;
  final String? _mockVersion;

  MockStorageInfoPlatform({
    List<StorageInfo>? mockStorages,
    String? mockVersion,
  })  : _mockStorages = mockStorages ?? [],
        _mockVersion = mockVersion;

  @override
  Future<String?> getPlatformVersion() async => _mockVersion;

  @override
  Future<List<StorageInfo>> getStorageInfo() async => _mockStorages;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StorageInfoPlugin', () {
    late MockStorageInfoPlatform mockPlatform;

    setUp(() {
      mockPlatform = MockStorageInfoPlatform(
        mockVersion: 'Android 13',
        mockStorages: [
          StorageInfo(
            path: '/storage/emulated/0',
            type: 'internal',
            totalSpace: 64000000000,
            usedSpace: 32000000000,
            freeSpace: 32000000000,
          ),
          StorageInfo(
            path: '/storage/sdcard1',
            type: 'sd_card',
            totalSpace: 128000000000,
            usedSpace: 64000000000,
            freeSpace: 64000000000,
          ),
        ],
      );
      StorageInfoPlatform.instance = mockPlatform;
    });

    test('getPlatformVersion returns correct version', () async {
      final version = await StorageInfoPlugin.getPlatformVersion();
      expect(version, 'Android 13');
    });

    test('getStorageInfo returns list of StorageInfo', () async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      expect(storages.length, 2);
      expect(storages[0].path, '/storage/emulated/0');
      expect(storages[0].type, 'internal');
      expect(storages[1].path, '/storage/sdcard1');
      expect(storages[1].type, 'sd_card');
    });

    test('getStorageInfo returns empty list when no storage', () async {
      StorageInfoPlatform.instance = MockStorageInfoPlatform(
        mockVersion: 'Android 13',
        mockStorages: [],
      );

      final storages = await StorageInfoPlugin.getStorageInfo();
      expect(storages, isEmpty);
    });

    test('getPlatformVersion returns null when not available', () async {
      StorageInfoPlatform.instance = MockStorageInfoPlatform(
        mockVersion: null,
        mockStorages: [],
      );

      final version = await StorageInfoPlugin.getPlatformVersion();
      expect(version, isNull);
    });

    test('getStorageInfo returns correct storage details', () async {
      final storages = await StorageInfoPlugin.getStorageInfo();
      final internal = storages[0];

      expect(internal.totalSpace, 64000000000);
      expect(internal.usedSpace, 32000000000);
      expect(internal.freeSpace, 32000000000);
      expect(internal.usedPercentage, 50.0);
    });

    test('handles multiple storage types', () async {
      StorageInfoPlatform.instance = MockStorageInfoPlatform(
        mockVersion: 'Android 13',
        mockStorages: [
          StorageInfo(
            path: '/data',
            type: 'internal',
            totalSpace: 64000000000,
            usedSpace: 32000000000,
            freeSpace: 32000000000,
          ),
          StorageInfo(
            path: '/storage/sdcard1',
            type: 'sd_card',
            totalSpace: 128000000000,
            usedSpace: 64000000000,
            freeSpace: 64000000000,
          ),
          StorageInfo(
            path: '/storage/usb',
            type: 'usb',
            totalSpace: 256000000000,
            usedSpace: 128000000000,
            freeSpace: 128000000000,
          ),
        ],
      );

      final storages = await StorageInfoPlugin.getStorageInfo();

      expect(storages.length, 3);
      expect(storages.map((s) => s.type).toList(), ['internal', 'sd_card', 'usb']);
    });

    test('handles large storage values', () async {
      StorageInfoPlatform.instance = MockStorageInfoPlatform(
        mockVersion: 'Android 13',
        mockStorages: [
          StorageInfo(
            path: '/storage/large',
            type: 'external',
            totalSpace: 2000000000000, // 2 TB
            usedSpace: 1000000000000,
            freeSpace: 1000000000000,
          ),
        ],
      );

      final storages = await StorageInfoPlugin.getStorageInfo();
      final large = storages[0];

      expect(large.totalSpaceGB, greaterThan(1800));
      expect(large.usedSpaceGB, greaterThan(900));
    });

    test('validates storage calculations', () async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        expect(storage.totalSpace, storage.usedSpace + storage.freeSpace);
        expect(storage.usedPercentage, lessThanOrEqualTo(100));
        expect(storage.usedPercentage, greaterThanOrEqualTo(0));
      }
    });

    test('handles concurrent calls', () async {
      final futures = List.generate(
        5,
            (_) => StorageInfoPlugin.getStorageInfo(),
      );

      final results = await Future.wait(futures);

      expect(results.length, 5);
      for (final result in results) {
        expect(result.length, 2);
        expect(result[0].path, '/storage/emulated/0');
      }
    });

    test('static methods call platform instance', () async {
      var versionCalled = false;
      var storageInfoCalled = false;

      final testPlatform = _TestCallTrackingPlatform(
        onGetPlatformVersion: () => versionCalled = true,
        onGetStorageInfo: () => storageInfoCalled = true,
      );

      StorageInfoPlatform.instance = testPlatform;

      await StorageInfoPlugin.getPlatformVersion();
      expect(versionCalled, true);

      await StorageInfoPlugin.getStorageInfo();
      expect(storageInfoCalled, true);
    });
  });
}

class _TestCallTrackingPlatform extends StorageInfoPlatform with MockPlatformInterfaceMixin {
  final Function() onGetPlatformVersion;
  final Function() onGetStorageInfo;

  _TestCallTrackingPlatform({
    required this.onGetPlatformVersion,
    required this.onGetStorageInfo,
  });

  @override
  Future<String?> getPlatformVersion() async {
    onGetPlatformVersion();
    return 'Test';
  }

  @override
  Future<List<StorageInfo>> getStorageInfo() async {
    onGetStorageInfo();
    return [];
  }
}
