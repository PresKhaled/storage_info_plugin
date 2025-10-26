import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:storage_info_plugin/storage_info.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('StorageInfoPlugin Integration Tests', () {
    testWidgets('getPlatformVersion returns Android version', (tester) async {
      final version = await StorageInfoPlugin.getPlatformVersion();

      expect(version, isNotNull);
      expect(version, isNotEmpty);
      expect(version, contains('Android'));
    });

    testWidgets('getStorageInfo returns at least internal storage', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      expect(storages, isNotEmpty);
      expect(storages.any((s) => s.type == 'internal' || s.type == 'external'), true);
    });

    testWidgets('all storages have valid paths', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        expect(storage.path, isNotEmpty);
        expect(storage.path, startsWith('/'));
        print('Storage Path: ${storage.path}');
      }
    });

    testWidgets('all storages have valid types', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      const validTypes = ['internal', 'external', 'sd_card', 'usb'];

      for (final storage in storages) {
        expect(storage.type, isNotEmpty);
        expect(validTypes, contains(storage.type));
        print('Storage Type: ${storage.type}');
      }
    });

    testWidgets('all storages have positive space values', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        expect(storage.totalSpace, greaterThan(0));
        expect(storage.usedSpace, greaterThanOrEqualTo(0));
        expect(storage.freeSpace, greaterThanOrEqualTo(0));

        print('Storage: ${storage.type}');
        print('  Total: ${storage.totalSpaceGB.toStringAsFixed(2)} GB');
        print('  Used: ${storage.usedSpaceGB.toStringAsFixed(2)} GB');
        print('  Free: ${storage.freeSpaceGB.toStringAsFixed(2)} GB');
      }
    });

    testWidgets('total space equals used plus free space', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        expect(
          storage.totalSpace,
          storage.usedSpace + storage.freeSpace,
          reason: 'Total space must equal used + free for ${storage.path}',
        );
      }
    });

    testWidgets('used percentage is between 0 and 100', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        expect(storage.usedPercentage, greaterThanOrEqualTo(0));
        expect(storage.usedPercentage, lessThanOrEqualTo(100));
        print('${storage.type}: ${storage.usedPercentage.toStringAsFixed(1)}% used');
      }
    });

    testWidgets('GB conversions are reasonable', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        expect(storage.totalSpaceGB, greaterThan(0));
        expect(storage.usedSpaceGB, greaterThanOrEqualTo(0));
        expect(storage.freeSpaceGB, greaterThanOrEqualTo(0));

        expect(storage.totalSpaceGB, lessThan(10000));
      }
    });

    testWidgets('can call getStorageInfo multiple times', (tester) async {
      final storages1 = await StorageInfoPlugin.getStorageInfo();
      final storages2 = await StorageInfoPlugin.getStorageInfo();

      expect(storages1.length, storages2.length);

      for (int i = 0; i < storages1.length; i++) {
        expect(storages1[i].path, storages2[i].path);
        expect(storages1[i].type, storages2[i].type);
      }
    });

    testWidgets('storage info is consistent', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      await tester.pumpAndSettle(const Duration(seconds: 1));

      final storagesAgain = await StorageInfoPlugin.getStorageInfo();

      expect(storages.length, storagesAgain.length);

      for (int i = 0; i < storages.length; i++) {
        expect(storages[i].path, storagesAgain[i].path);
        expect(storages[i].type, storagesAgain[i].type);
        expect(storages[i].totalSpace, storagesAgain[i].totalSpace);
      }
    });

    testWidgets('internal storage exists', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      final hasInternal = storages.any((s) =>
      s.type == 'internal' || s.type == 'external'
      );

      expect(hasInternal, true, reason: 'At least one internal/external storage must exist');
    });

    testWidgets('storage paths are unique', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      final paths = storages.map((s) => s.path).toList();
      final uniquePaths = paths.toSet();

      expect(paths.length, uniquePaths.length, reason: 'All storage paths must be unique');
    });

    testWidgets('toMap and fromMap are reversible', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        final map = storage.toMap();
        final recreated = StorageInfo.fromMap(map);

        expect(recreated.path, storage.path);
        expect(recreated.type, storage.type);
        expect(recreated.totalSpace, storage.totalSpace);
        expect(recreated.usedSpace, storage.usedSpace);
        expect(recreated.freeSpace, storage.freeSpace);
      }
    });

    testWidgets('toString produces readable output', (tester) async {
      final storages = await StorageInfoPlugin.getStorageInfo();

      for (final storage in storages) {
        final str = storage.toString();

        expect(str, contains('StorageInfo'));
        expect(str, contains(storage.path));
        expect(str, contains(storage.type));
        expect(str, contains('GB'));

        print(str);
      }
    });
  });
}
