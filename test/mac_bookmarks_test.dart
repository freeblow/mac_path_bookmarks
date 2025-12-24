import 'package:flutter_test/flutter_test.dart';
import 'package:mac_bookmarks/mac_bookmarks.dart';
import 'package:mac_bookmarks/mac_bookmarks_platform_interface.dart';
import 'package:mac_bookmarks/mac_bookmarks_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockMacBookmarksPlatform
    with MockPlatformInterfaceMixin
    implements MacBookmarksPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final MacBookmarksPlatform initialPlatform = MacBookmarksPlatform.instance;

  test('$MethodChannelMacBookmarks is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelMacBookmarks>());
  });

  test('getPlatformVersion', () async {
    MacBookmarks macBookmarksPlugin = MacBookmarks();
    MockMacBookmarksPlatform fakePlatform = MockMacBookmarksPlatform();
    MacBookmarksPlatform.instance = fakePlatform;

    expect(await macBookmarksPlugin.getPlatformVersion(), '42');
  });
}
