import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

class UpdateService {
  static const String releaseUrl =
      'https://api.github.com/repos/nacoz99/Ojol-Minangkabau/releases/latest';

  static Future<Map<String, dynamic>?> checkUpdate() async {
    try {
      final response = await http.get(
        Uri.parse(releaseUrl),
        headers: {'Accept': 'application/vnd.github+json'},
      );

      if (response.statusCode != 200) return null;

      final release = jsonDecode(response.body) as Map<String, dynamic>;
      final version =
          (release['tag_name'] ?? '').toString().replaceFirst(RegExp(r'^v'), '');

      final package = await PackageInfo.fromPlatform();

      if (_compareVersions(version.split('+').first, package.version) <= 0) {
        return null;
      }

      final assets = release['assets'] as List<dynamic>? ?? [];

      Map<String, dynamic>? apk;
      for (final item in assets) {
        final asset = Map<String, dynamic>.from(item as Map);
        if ((asset['name'] ?? '').toString().endsWith('.apk')) {
          apk = asset;
          break;
        }
      }

      if (apk == null) return null;

      return {
        'version': version,
        'url': apk['browser_download_url'],
        'notes': release['body'] ?? '',
      };
    } catch (_) {
      return null;
    }
  }

  static int _compareVersions(String a, String b) {
    final av = a.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final bv = b.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (var i = 0; i < 3; i++) {
      final x = i < av.length ? av[i] : 0;
      final y = i < bv.length ? bv[i] : 0;
      if (x != y) return x.compareTo(y);
    }
    return 0;
  }

  static Future<void> downloadAndInstall(
    String url,
    void Function(double progress) onProgress,
  ) async {
    final client = http.Client();

    try {
      final request = http.Request('GET', Uri.parse(url));
      final response = await client.send(request);

      if (response.statusCode != 200) {
        throw Exception('Gagal mengunduh APK.');
      }

      final directory = await getApplicationSupportDirectory();
      final file = File('${directory.path}/ojol-minangkabau-update.apk');

      final total = response.contentLength ?? 0;
      var received = 0;

      final sink = file.openWrite();

      try {
        await for (final chunk in response.stream) {
          sink.add(chunk);
          received += chunk.length;
          onProgress(total > 0 ? received / total : 0);
        }
      } finally {
        await sink.close();
      }

      if (received == 0 || (total > 0 && received != total)) {
        throw Exception('Unduhan APK tidak lengkap.');
      }

      onProgress(1);

      final result = await OpenFilex.open(
        file.path,
        type: 'application/vnd.android.package-archive',
      );

      if (result.type != ResultType.done) {
        throw Exception('Gagal membuka pemasang APK: ${result.message}');
      }
    } finally {
      client.close();
    }
  }
}
