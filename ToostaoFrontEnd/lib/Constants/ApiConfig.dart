// lib/Constants/ApiConfig.dart
import 'package:flutter/foundation.dart';

class ApiConfig {
  static const bool usarLocal = true;

  static String get base {
    if (!usarLocal) return 'https://toostaoapi.vercel.app';
    return kIsWeb
        ? 'http://localhost/toostao/ApiToostao'
        : 'http://10.0.2.2/toostao/ApiToostao';
  }

  static String url(String caminho) =>
      usarLocal ? '$base/index.php$caminho' : '$base$caminho';
}