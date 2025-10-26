import 'package:flutter_test/flutter_test.dart';
import 'package:storage_info_plugin/storage_info.dart';

void main() {
  group('StorageInfo', () {
    test('creates instance with correct values', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 64000000000, // 64 GB
        usedSpace: 32000000000, // 32 GB
        freeSpace: 32000000000, // 32 GB
      );

      expect(storage.path, '/storage/emulated/0');
      expect(storage.type, 'internal');
      expect(storage.totalSpace, 64000000000);
      expect(storage.usedSpace, 32000000000);
      expect(storage.freeSpace, 32000000000);
    });

    test('fromMap creates instance correctly', () {
      final map = {
        'path': '/storage/sdcard1',
        'type': 'sd_card',
        'totalSpace': 128000000000,
        'usedSpace': 64000000000,
        'freeSpace': 64000000000,
      };

      final storage = StorageInfo.fromMap(map);

      expect(storage.path, '/storage/sdcard1');
      expect(storage.type, 'sd_card');
      expect(storage.totalSpace, 128000000000);
      expect(storage.usedSpace, 64000000000);
      expect(storage.freeSpace, 64000000000);
    });

    test('toMap returns correct map', () {
      final storage = StorageInfo(
        path: '/storage/usb',
        type: 'usb',
        totalSpace: 256000000000,
        usedSpace: 128000000000,
        freeSpace: 128000000000,
      );

      final map = storage.toMap();

      expect(map['path'], '/storage/usb');
      expect(map['type'], 'usb');
      expect(map['totalSpace'], 256000000000);
      expect(map['usedSpace'], 128000000000);
      expect(map['freeSpace'], 128000000000);
    });

    test('totalSpaceGB returns correct gigabytes', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 64000000000, // 64 GB
        usedSpace: 0,
        freeSpace: 64000000000,
      );

      expect(storage.totalSpaceGB, closeTo(59.6, 0.1));
    });

    test('usedSpaceGB returns correct gigabytes', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 64000000000,
        usedSpace: 32000000000, // 32 GB
        freeSpace: 32000000000,
      );

      expect(storage.usedSpaceGB, closeTo(29.8, 0.1));
    });

    test('freeSpaceGB returns correct gigabytes', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 64000000000,
        usedSpace: 32000000000,
        freeSpace: 32000000000, // 32 GB
      );

      expect(storage.freeSpaceGB, closeTo(29.8, 0.1));
    });

    test('usedPercentage returns correct percentage', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 100000000000,
        usedSpace: 75000000000,
        freeSpace: 25000000000,
      );

      expect(storage.usedPercentage, 75.0);
    });

    test('usedPercentage with zero total returns infinity', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 0,
        usedSpace: 0,
        freeSpace: 0,
      );

      expect(storage.usedPercentage.isNaN, true);
    });

    test('toString returns formatted string', () {
      final storage = StorageInfo(
        path: '/storage/emulated/0',
        type: 'internal',
        totalSpace: 64000000000,
        usedSpace: 32000000000,
        freeSpace: 32000000000,
      );

      final str = storage.toString();

      expect(str, contains('StorageInfo'));
      expect(str, contains('/storage/emulated/0'));
      expect(str, contains('internal'));
      expect(str, contains('GB'));
    });

    test('handles large storage values correctly', () {
      final storage = StorageInfo(
        path: '/storage/large',
        type: 'external',
        totalSpace: 2000000000000, // 2 TB
        usedSpace: 1000000000000, // 1 TB
        freeSpace: 1000000000000, // 1 TB
      );

      expect(storage.totalSpaceGB, greaterThan(1800));
      expect(storage.usedSpaceGB, greaterThan(900));
      expect(storage.freeSpaceGB, greaterThan(900));
      expect(storage.usedPercentage, 50.0);
    });

    test('handles small storage values correctly', () {
      final storage = StorageInfo(
        path: '/storage/small',
        type: 'usb',
        totalSpace: 1024 * 1024 * 1024, // 1 GB
        usedSpace: 512 * 1024 * 1024, // 512 MB
        freeSpace: 512 * 1024 * 1024, // 512 MB
      );

      expect(storage.totalSpaceGB, closeTo(1.0, 0.01));
      expect(storage.usedSpaceGB, closeTo(0.5, 0.01));
      expect(storage.freeSpaceGB, closeTo(0.5, 0.01));
    });

    test('validates different storage types', () {
      final internalStorage = StorageInfo(
        path: '/data',
        type: 'internal',
        totalSpace: 64000000000,
        usedSpace: 32000000000,
        freeSpace: 32000000000,
      );

      final sdCardStorage = StorageInfo(
        path: '/storage/sdcard1',
        type: 'sd_card',
        totalSpace: 128000000000,
        usedSpace: 64000000000,
        freeSpace: 64000000000,
      );

      final usbStorage = StorageInfo(
        path: '/storage/usb',
        type: 'usb',
        totalSpace: 256000000000,
        usedSpace: 128000000000,
        freeSpace: 128000000000,
      );

      expect(internalStorage.type, 'internal');
      expect(sdCardStorage.type, 'sd_card');
      expect(usbStorage.type, 'usb');
    });
  });
}
