import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'mac_bookmarks_platform_interface.dart';

/// An implementation of [MacBookmarksPlatform] that uses method channels.
class MethodChannelMacBookmarks extends MacBookmarksPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('mac_bookmarks');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
