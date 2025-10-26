import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storage_info_plugin/src/storage_info_plugin_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MethodChannelStorageInfo', () {
    late MethodChannelStorageInfo platform;
    late List<MethodCall> methodCalls;

    setUp(() {
      platform = MethodChannelStorageInfo();
      methodCalls = [];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          methodCalls.add(methodCall);

          switch (methodCall.method) {
            case 'getPlatformVersion':
              return 'Android 13';
            case 'getStorageInfo':
              return [
                {
                  'path': '/storage/emulated/0',
                  'type': 'internal',
                  'totalSpace': 64000000000,
                  'usedSpace': 32000000000,
                  'freeSpace': 32000000000,
                },
                {
                  'path': '/storage/sdcard1',
                  'type': 'sd_card',
                  'totalSpace': 128000000000,
                  'usedSpace': 64000000000,
                  'freeSpace': 64000000000,
                },
              ];
            default:
              return null;
          }
        },
      );
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(platform.methodChannel, null);
    });

    test('getPlatformVersion returns correct version', () async {
      final version = await platform.getPlatformVersion();
      expect(version, 'Android 13');
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'getPlatformVersion');
    });

    test('getStorageInfo returns list of StorageInfo', () async {
      final storages = await platform.getStorageInfo();

      expect(storages.length, 2);
      expect(storages[0].path, '/storage/emulated/0');
      expect(storages[0].type, 'internal');
      expect(storages[0].totalSpace, 64000000000);
      expect(storages[1].path, '/storage/sdcard1');
      expect(storages[1].type, 'sd_card');
      expect(methodCalls.length, 1);
      expect(methodCalls[0].method, 'getStorageInfo');
    });

    test('getStorageInfo returns empty list when no storage', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          if (methodCall.method == 'getStorageInfo') {
            return <Map<String, dynamic>>[];
          }
          return null;
        },
      );

      final storages = await platform.getStorageInfo();
      expect(storages, isEmpty);
    });

    test('getStorageInfo throws exception on PlatformException', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          if (methodCall.method == 'getStorageInfo') {
            throw PlatformException(
              code: 'STORAGE_ERROR',
              message: 'Failed to get storage',
            );
          }
          return null;
        },
      );

      expect(
            () => platform.getStorageInfo(),
        throwsA(isA<Exception>().having(
              (e) => e.toString(),
          'message',
          contains('Failed to get storage info'),
        )),
      );
    });

    test('getStorageInfo handles single storage correctly', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          if (methodCall.method == 'getStorageInfo') {
            return [
              {
                'path': '/data',
                'type': 'internal',
                'totalSpace': 32000000000,
                'usedSpace': 16000000000,
                'freeSpace': 16000000000,
              },
            ];
          }
          return null;
        },
      );

      final storages = await platform.getStorageInfo();
      expect(storages.length, 1);
      expect(storages[0].path, '/data');
      expect(storages[0].type, 'internal');
    });

    test('getStorageInfo handles USB storage correctly', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          if (methodCall.method == 'getStorageInfo') {
            return [
              {
                'path': '/storage/usb',
                'type': 'usb',
                'totalSpace': 256000000000,
                'usedSpace': 128000000000,
                'freeSpace': 128000000000,
              },
            ];
          }
          return null;
        },
      );

      final storages = await platform.getStorageInfo();
      expect(storages.length, 1);
      expect(storages[0].type, 'usb');
      expect(storages[0].totalSpaceGB, greaterThan(200));
    });

    test('getPlatformVersion returns null when platform returns null', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          if (methodCall.method == 'getPlatformVersion') {
            return null;
          }
          return null;
        },
      );

      final version = await platform.getPlatformVersion();
      expect(version, isNull);
    });

    test('method channel name is correct', () {
      expect(platform.methodChannel.name, 'storage_info_plugin');
    });

    test('getStorageInfo handles large number of storages', () async {
      final largeStorageList = List.generate(
        10,
            (index) => {
          'path': '/storage/path$index',
          'type': index % 2 == 0 ? 'internal' : 'sd_card',
          'totalSpace': 64000000000 * (index + 1),
          'usedSpace': 32000000000 * (index + 1),
          'freeSpace': 32000000000 * (index + 1),
        },
      );

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        platform.methodChannel,
            (MethodCall methodCall) async {
          if (methodCall.method == 'getStorageInfo') {
            return largeStorageList;
          }
          return null;
        },
      );

      final storages = await platform.getStorageInfo();
      expect(storages.length, 10);
      expect(storages[0].path, '/storage/path0');
      expect(storages[9].path, '/storage/path9');
    });
  });
}
