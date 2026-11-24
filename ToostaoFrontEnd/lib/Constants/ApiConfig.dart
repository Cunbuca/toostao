// lib/Constants/ApiConfig.dart
import 'package:flutter/foundation.dart';

class ApiConfig {
  /// true = XAMPP local, false = Vercel (produção)
  static const bool usarLocal = true;

  static String get base {
    if (!usarLocal) return 'https://toostaoapi.vercel.app';
    return kIsWeb
      ? 'http://localhost/Toostao.04.11/ApiToostao'
      : 'http://10.0.2.2/Toostao.04.11/ApiToostao';
  }

  /// Monta a URL completa. Ex.: ApiConfig.url('/Controller/login')
  static String url(String caminho) =>
      usarLocal ? '$base/index.php$caminho' : '$base$caminho';
}