# Storage Info Plugin

A Flutter plugin to get complete device storage information, including internal storage, external SD card, and USB units.

## Features

- ✅ Get all available storage paths.
- ✅ Total space information for each storage unit.
- ✅ Used space information.
- ✅ Remaining space information.
- ✅ Supports Android 5.0 (API 21) and above.
- ✅ Supports internal storage.
- ✅ Supports external SD card.
- ✅ Supports USB Storage.

## Installation

Add the following line to `pubspec.yaml`:

```yaml
dependencies:
  storage_info_plugin:
    git:
      url: https://github.com/PresKhaled/storage_info_plugin.git
```

Then run:

```bash
flutter pub get
```

## Permissions

Obtaining permissions is your responsibility.

## Usage

```dart
import 'package:storage_info_plugin/storage_info.dart';

// Get Platform Version.
String? version = await StorageInfoPlugin.getPlatformVersion();
print('Platform: $version');

// Get Storage Info.
List<StorageInfo> storages = await StorageInfoPlugin.getStorageInfo();

// Displaying Info.
for (var storage in storages) {
    print('Type: ${storage.type}');
    print('Path: ${storage.path}');
    print('Total Space: ${storage.totalSpaceGB.toStringAsFixed(2)} GB');
    print('Used Space: ${storage.usedSpaceGB.toStringAsFixed(2)} GB');
    print('Free Space: ${storage.freeSpaceGB.toStringAsFixed(2)} GB');
    print('Used Percentage: ${storage.usedPercentage.toStringAsFixed(1)}%');
    print('---');
}
```

## StorageInfo Class

```dart
class StorageInfo {
  final String path;           // Storage path.
  final String type;           // Storage type: internal, sd_card, usb.
  final int totalSpace;        // Total space in bytes.
  final int usedSpace;         // Used space in bytes.
  final int freeSpace;         // Free space in bytes.
  
  double get totalSpaceGB;     // Total space in gigabytes.
  double get usedSpaceGB;      // Used space in gigabytes.
  double get freeSpaceGB;      // Free space in gigabytes.
  double get usedPercentage;   // Usage percentage.
}
```

## Full Example

```dart
import 'package:flutter/material.dart';
import 'package:storage_info_plugin/storage_info.dart';

class StorageInfoScreen extends StatefulWidget {
  @override
  _StorageInfoScreenState createState() => _StorageInfoScreenState();
}

class _StorageInfoScreenState extends State<StorageInfoScreen> {
  List<StorageInfo> _storages = [];
  bool _loading = true;
  String _platformVersion = 'Unknown';

  @override
  void initState() {
    super.initState();
    _initPlatformState();
  }

  Future<void> _initPlatformState() async {
    final version = await StorageInfoPlugin.getPlatformVersion();
    setState(() => _platformVersion = version ?? 'Unknown');

    await _loadStorageInfo();
  }

  Future<void> _loadStorageInfo() async {
    try {
      final storages = await StorageInfoPlugin.getStorageInfo();
      setState(() {
        _storages = storages;
        _loading = false;
      });
    } catch (e) {
      print('Error: $e');
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Center(child: CircularProgressIndicator());
    }

    return ListView.builder(
      itemCount: _storages.length,
      itemBuilder: (context, index) {
        final storage = _storages[index];
        return ListTile(
          title: Text(storage.type),
          subtitle: Text(
              'Free: ${storage.freeSpaceGB.toStringAsFixed(2)} GB / '
                  'Total: ${storage.totalSpaceGB.toStringAsFixed(2)} GB'
          ),
        );
      },
    );
  }
}
```

## Running the Example

```bash
cd example
flutter run
```

## Tests
### Unit Tests
bash# Run all tests.
`flutter test`

### With coverage report
`flutter test --coverage`

### Integration Tests
bash# Make sure you have an Android device connected or an emulator running.
`flutter devices`

# Run integration tests
```bash
cd example
flutter test integration_test/
Run all tests
bash# Linux/Mac
chmod +x run_tests.sh
./run_tests.sh
```

# Windows
run_tests.bat

## Environment

- Flutter SDK: >=3.0.0
- Dart SDK: >=3.0.0
- Android: minSdkVersion 21 (Android 5.0)

## License

MIT License

## Contribution

Contributions are welcome!
