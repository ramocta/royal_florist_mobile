import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  /// true  = pakai backend hosting (untuk HP asli / APK).
  /// false = pakai backend lokal (php artisan serve) saat development.
  static const bool pakaiHosting = true;

  /// Alamat backend hosting. Tanpa garis miring di akhir.
  static const String hostingUrl = 'https://royalflorist.pbltifnganjuk.com/api';

  /// Hanya dipakai kalau pakaiHosting = false dan menjalankan di HP asli.
  /// Isi IP laptop di WiFi yang sama, contoh '192.168.1.10'.
  /// Kosongkan untuk Chrome / emulator.
  /// Laravel harus dijalankan: php artisan serve --host=0.0.0.0
  static const String ipPerangkatAsli = '';

  static String get baseUrl {
    if (pakaiHosting) return hostingUrl;

    if (ipPerangkatAsli.isNotEmpty) {
      return 'http://$ipPerangkatAsli:8000/api';
    }
    if (kIsWeb) return 'http://localhost:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api'; // emulator Android
    }
    return 'http://localhost:8000/api'; // iOS simulator
  }

  static const Duration timeout = Duration(seconds: 15);

  static String? fotoUrl(int id, String? foto) {
    if (foto == null || foto.isEmpty) return null;
    return '$baseUrl/produk-foto/$id?f=${Uri.encodeQueryComponent(foto)}';
  }
}