import 'dart:io';
import 'dart:async';
import 'package:flutter/services.dart';


class SecureFile {
  final FileSystemEntity  file;
  final Uint8List bookmark;

  SecureFile({
    required this.file,
    required this.bookmark,
  });
}