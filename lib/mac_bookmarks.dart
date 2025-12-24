import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';

import 'package:flutter/services.dart';
import 'package:mac_bookmarks/SecureFile.dart';
import 'mac_bookmarks_platform_interface.dart';

class MacBookmarks {
  static const MethodChannel _channel =
  const MethodChannel('mauro/mac_bookmarks');

  /// Right now always returns a global (stateless) singleton instance.
  factory MacBookmarks() => _instance;

  MacBookmarks._();

  static final _instance = MacBookmarks._();

  /// Create a security aware bookmark for the given [entity].
  Future<String> bookmark(FileSystemEntity entity) async {
    return await _channel
        .invokeMethod('bookmarkData', {'file': entity.absolute.path});
  }

  Uint8List stringToData(String s) {
    return Uint8List.fromList(utf8.encode(s));
  }

  /// Converts the given bookmark, created previously with [bookmark]
  /// back into either a File or a Directory depending on the optional value of [isDirectory], which defaults to false.
  /// Before accessing it, it is still required to call
  /// [startAccessingSecurityScopedResource]
  Future<SecureFile> resolveBookmark(String bookmark,
      {bool isDirectory = false}) async {
    // final String filePath = await _channel
    //     .invokeMethod('URLByResolvingBookmarkData', {'bookmark': bookmark});
    final result = await _channel.invokeMethod('URLByResolvingBookmarkData', {'bookmark': bookmark});
    final map = Map<String, Object?>.from(result);

    final path = map['path'] as String;
    final mBookmark = (map['bookmark'] ?? "") as String;
    if (isDirectory) {
      return SecureFile(file: Directory(path), bookmark: stringToData(mBookmark));
    } else {
      return SecureFile(file: File(path), bookmark: stringToData(mBookmark));
    }
  }

  /// Allows you to access the given FileSystemEntity. (which was previously stored
  /// as security aware bookmark).
  /// You should call [stopAccessingSecurityScopedResource] afterwards.
  Future<bool> startAccessingSecurityScopedResource(
      FileSystemEntity entity) async {
    return await _channel.invokeMethod(
        'startAccessingSecurityScopedResource', {'file': entity.absolute.path});
  }

  /// Frees resources associated with the security scoped resource.
  /// see [apple docs](https://developer.apple.com/documentation/foundation/nsurl/1413736-stopaccessingsecurityscopedresou?language=objc) for details.
  Future<bool> stopAccessingSecurityScopedResource(
      FileSystemEntity entity) async {
    return await _channel.invokeMethod(
        'stopAccessingSecurityScopedResource', {'file': entity.absolute.path});
  }
}
