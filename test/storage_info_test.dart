import 'package:flutter_test/flutter_test.dart';
import 'package:storage_info_plugin/storage_info.dart';
import 'package:storage_info_plugin/storage_info_platform_interface.dart';
import 'package:storage_info_plugin/storage_info_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockStorageInfoPlatform
    with MockPlatformInterfaceMixin
    implements StorageInfoPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final StorageInfoPlatform initialPlatform = StorageInfoPlatform.instance;

  test('$MethodChannelStorageInfo is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelStorageInfo>());
  });

  test('getPlatformVersion', () async {
    StorageInfo storageInfoPlugin = StorageInfo();
    MockStorageInfoPlatform fakePlatform = MockStorageInfoPlatform();
    StorageInfoPlatform.instance = fakePlatform;

    expect(await storageInfoPlugin.getPlatformVersion(), '42');
  });
}
