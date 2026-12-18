import 'dart:convert';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';

enum UpdateStatus { updateAvailable, upToDate, offlineOrError }

class UpdateCheckResult {
  final UpdateStatus status;
  final String currentVersion;
  final String? latestVersion;
  final String? downloadUrl;
  final String? releasePageUrl;
  final String? releaseNotes;

  const UpdateCheckResult({
    required this.status,
    required this.currentVersion,
    this.latestVersion,
    this.downloadUrl,
    this.releasePageUrl,
    this.releaseNotes,
  });
}

class UpdateChecker {
  static const String currentVersion = '1.2.0';
  static const String repoOwner = 'aliazizdbab';
  static const String repoName = 'hoistcalc-pro';
  static const String latestReleaseApi =
      'https://api.github.com/repos/$repoOwner/$repoName/releases/latest';
  static const String releasesWebUrl =
      'https://github.com/$repoOwner/$repoName/releases';

  /// Compares two semantic version strings (e.g. "v1.2.0" vs "1.1.0").
  static bool isNewerVersion(String latestRaw, String currentRaw) {
    final latest = _parseSemVer(latestRaw);
    final current = _parseSemVer(currentRaw);
    for (var i = 0; i < 3; i++) {
      if (latest[i] > current[i]) return true;
      if (latest[i] < current[i]) return false;
    }
    return false;
  }

  static List<int> _parseSemVer(String raw) {
    final cleaned = raw.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first.split('-').first;
    final parts = cleaned.split('.');
    return [
      parts.isNotEmpty ? (int.tryParse(parts[0]) ?? 0) : 0,
      parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
      parts.length > 2 ? (int.tryParse(parts[2]) ?? 0) : 0,
    ];
  }

  /// Checks GitHub Releases API for a newer APK release.
  /// Safe to call offline — returns [UpdateStatus.offlineOrError] without throwing.
  static Future<UpdateCheckResult> checkForUpdate() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 6);
    try {
      final request = await client.getUrl(Uri.parse(latestReleaseApi));
      request.headers.set('Accept', 'application/vnd.github+json');
      request.headers.set('User-Agent', 'HoistCalc-Pro/$currentVersion');
      final response = await request.close().timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) {
        return const UpdateCheckResult(
          status: UpdateStatus.offlineOrError,
          currentVersion: currentVersion,
        );
      }

      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;
      final tagName = (data['tag_name'] as String? ?? '').trim();
      final htmlUrl = (data['html_url'] as String? ?? releasesWebUrl).trim();
      final notes = (data['body'] as String? ?? '').trim();

      String? apkUrl;
      final assets = data['assets'] as List<dynamic>? ?? const [];
      for (final item in assets) {
        final asset = item as Map<String, dynamic>;
        final name = (asset['name'] as String? ?? '').toLowerCase();
        if (name.endsWith('.apk')) {
          apkUrl = asset['browser_download_url'] as String?;
          break;
        }
      }

      final cleanLatest = tagName.replaceFirst(RegExp(r'^[vV]'), '');
      if (tagName.isNotEmpty && isNewerVersion(tagName, currentVersion)) {
        return UpdateCheckResult(
          status: UpdateStatus.updateAvailable,
          currentVersion: currentVersion,
          latestVersion: cleanLatest,
          downloadUrl: apkUrl ?? htmlUrl,
          releasePageUrl: htmlUrl,
          releaseNotes: notes,
        );
      }

      return UpdateCheckResult(
        status: UpdateStatus.upToDate,
        currentVersion: currentVersion,
        latestVersion: cleanLatest.isEmpty ? currentVersion : cleanLatest,
        releasePageUrl: htmlUrl,
      );
    } catch (_) {
      return const UpdateCheckResult(
        status: UpdateStatus.offlineOrError,
        currentVersion: currentVersion,
      );
    } finally {
      client.close(force: true);
    }
  }

  static Future<bool> openDownloadUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
