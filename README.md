# Storage Info Plugin

A Flutter plugin to get complete device storage information, including internal storage, external SD card, and USB units.

## Features

- ✅ Get all available storage paths
- ✅ Total space information for each storage unit
- ✅ Used space information
- ✅ Remaining space information
- ✅ Supports Android 5.0 (API 21) and above
- ✅ Supports internal storage
- ✅ Supports external SD card
- ✅ Supports USB Storage

## Installation

Add the following line to `pubspec.yaml`:

```yaml
dependencies:
  storage_info_plugin:
    git:
      url: https://github.com/yourusername/storage_info_plugin.git
```

Then run:

```bash
flutter pub get
```

## Required Permissions

Permissions are automatically added when the plugin is installed:

```xml
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
```

For devices running Android 6.0 (API 23) and above, permissions must be requested at runtime. You can use a package like `permission_handler`.

## Usage

```dart
import 'package:storage_info_plugin/storage_info_plugin.dart';

// Get storage information
List<StorageInfo> storages = await StorageInfoPlugin.getStorageInfo();

// Display the information
for (var storage in storages) {
  print('Type: ${storage.type}');
  print('Path: ${storage.path}');
  print('Total Space: ${storage.totalSpaceGB.toStringAsFixed(2)} GB');
  print('Used Space: ${storage.usedSpaceGB.toStringAsFixed(2)} GB');
  print('Free Space: ${storage.freeSpaceGB.toStringAsFixed(2)} GB');
  print('Usage Percentage: ${storage.usedPercentage.toStringAsFixed(1)}%');
  print('---');
}
```

## StorageInfo Class

```dart
class StorageInfo {
  final String path;           // Storage path
  final String type;           // Storage type: internal, sd_card, usb
  final int totalSpace;        // Total space in bytes
  final int usedSpace;         // Used space in bytes
  final int freeSpace;         // Free space in bytes
  
  double get totalSpaceGB;     // Total space in gigabytes
  double get usedSpaceGB;      // Used space in gigabytes
  double get freeSpaceGB;      // Free space in gigabytes
  double get usedPercentage;   // Usage percentage
}
```

## Full Example

```dart
import 'package:flutter/material.dart';
import 'package:storage_info_plugin/storage_info_plugin.dart';

class StorageInfoScreen extends StatefulWidget {
  @override
  _StorageInfoScreenState createState() => _StorageInfoScreenState();
}

class _StorageInfoScreenState extends State<StorageInfoScreen> {
  List<StorageInfo> _storages = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStorageInfo();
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

## Requirements

- Flutter SDK: >=3.0.0
- Dart SDK: >=3.0.0
- Android: minSdkVersion 21 (Android 5.0)

## License

MIT License

## Contribution

Contributions are welcome!
