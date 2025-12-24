import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'mac_bookmarks_method_channel.dart';

abstract class MacBookmarksPlatform extends PlatformInterface {
  /// Constructs a MacBookmarksPlatform.
  MacBookmarksPlatform() : super(token: _token);

  static final Object _token = Object();

  static MacBookmarksPlatform _instance = MethodChannelMacBookmarks();

  /// The default instance of [MacBookmarksPlatform] to use.
  ///
  /// Defaults to [MethodChannelMacBookmarks].
  static MacBookmarksPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MacBookmarksPlatform] when
  /// they register themselves.
  static set instance(MacBookmarksPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
