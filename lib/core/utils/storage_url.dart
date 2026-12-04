import 'package:supabase_flutter/supabase_flutter.dart';

/// Konversi path Storage menjadi URL.
class StorageUrls {
  StorageUrls._();

  static SupabaseClient get _c => Supabase.instance.client;
  static final Map<String, _Cached> _signed = {};

  static bool isAsset(String? p) => p != null && p.startsWith('asset:');
  static String assetPath(String p) => p.substring(6);

  /// Aktifkan dengan --dart-define=IMG_TRANSFORM=true bila plan Supabase mendukung
  /// Image Transformations (plan berbayar). Bila mati, URL asli dipakai apa adanya.
  static const bool transformOn = bool.fromEnvironment('IMG_TRANSFORM');

  /// Bucket publik (profil, ruangan). [width] (piksel) meminta versi lebih kecil
  /// dari server bila transformasi aktif.
  static String publicUrl(String bucket, String path, {int? width}) {
    final s = _c.storage.from(bucket);
    if (transformOn && width != null) {
      return s.getPublicUrl(path, transform: TransformOptions(width: width, quality: 75));
    }
    return s.getPublicUrl(path);
  }

  /// Bucket privat (dokumen, kondisi, laporan, chat). URL ditembolok ~50 menit.
  static Future<String> signedUrl(String bucket, String path) async {
    final key = '$bucket/$path';
    final hit = _signed[key];
    if (hit != null && hit.expires.isAfter(DateTime.now())) return hit.url;
    final url = await _c.storage.from(bucket).createSignedUrl(path, 3600);
    _signed[key] = _Cached(url, DateTime.now().add(const Duration(minutes: 50)));
    return url;
  }
}

class _Cached {
  _Cached(this.url, this.expires);
  final String url;
  final DateTime expires;
}
