import 'package:flutter/foundation.dart' show kIsWeb;

/// Prepare a network image URL to be safer for Flutter Web rendering.
///
/// What it does:
/// - Trim whitespace and strip surrounding quotes
/// - Encode spaces and other unsafe characters (without double-encoding)
/// - Convert common Google Drive share links to direct-view links
/// - Optionally append a short cache-busting query param on web to avoid stale caches
String prepareNetworkImageUrl(String url, {bool bustCacheOnWeb = true}) {
  if (url.isEmpty) return url;

  // 1) Trim and remove wrapping quotes if present
  var cleaned = url.trim();
  if ((cleaned.startsWith('"') && cleaned.endsWith('"')) ||
      (cleaned.startsWith("'") && cleaned.endsWith("'"))) {
    cleaned = cleaned.substring(1, cleaned.length - 1);
  }

  // 2) Handle common Google Drive share formats
  //    Examples we normalize:
  //    - https://drive.google.com/file/d/<ID>/view?usp=sharing
  //    - https://drive.google.com/open?id=<ID>
  //    -> https://drive.google.com/uc?export=view&id=<ID>
  cleaned = _normalizeGoogleDriveUrl(cleaned);

  // 3) Safely encode spaces and other characters, avoiding double-encoding.
  //    We use Uri.parse + Uri.toString to normalize, but only when parseable.
  final parsed = Uri.tryParse(cleaned);
  if (parsed != null) {
    // Keep existing query intact; only ensure path/fragment encoding is valid.
    cleaned = Uri(
      scheme: parsed.scheme,
      userInfo: parsed.userInfo,
      host: parsed.host,
      port: parsed.hasPort ? parsed.port : null,
      pathSegments: parsed.pathSegments, // Keeps segments encoded properly
      query: parsed.query.isEmpty ? null : parsed.query,
      fragment: parsed.fragment.isEmpty ? null : parsed.fragment,
    ).toString();
  } else {
    // Fallback minimal: replace whitespace with %20
    cleaned = cleaned.replaceAll(RegExp(r"\s+"), '%20');
  }

  // 4) Lightweight cache-buster for web to avoid overly sticky caches.
  if (kIsWeb &&
      bustCacheOnWeb &&
      cleaned.isNotEmpty &&
      !cleaned.contains('v=')) {
    final sep = cleaned.contains('?') ? '&' : '?';
    final hash = cleaned.hashCode & 0xFFFFFF; // short, stable-ish
    cleaned = '$cleaned${sep}v=$hash';
  }

  return cleaned;
}

String _normalizeGoogleDriveUrl(String url) {
  if (!url.contains('drive.google.com')) return url;

  // Pattern: /file/d/<ID>/view
  final fileIdReg = RegExp(r"/file/d/([a-zA-Z0-9_-]+)/");
  final m = fileIdReg.firstMatch(url);
  if (m != null && m.groupCount >= 1) {
    final id = m.group(1);
    if (id != null && id.isNotEmpty) {
      // Use thumbnail format which works better with CORS on web
      return 'https://drive.google.com/thumbnail?id=$id&sz=w1000';
    }
  }

  // Pattern: open?id=<ID>
  final parsed = Uri.tryParse(url);
  if (parsed != null) {
    final id = parsed.queryParameters['id'];
    if (id != null && id.isNotEmpty) {
      // Use thumbnail format which works better with CORS on web
      return 'https://drive.google.com/thumbnail?id=$id&sz=w1000';
    }
  }

  // If already in uc?export=view format, convert to thumbnail
  if (url.contains('drive.google.com/uc?export=view')) {
    final idMatch = RegExp(r'[?&]id=([a-zA-Z0-9_-]+)').firstMatch(url);
    if (idMatch != null) {
      final id = idMatch.group(1);
      if (id != null && id.isNotEmpty) {
        return 'https://drive.google.com/thumbnail?id=$id&sz=w1000';
      }
    }
  }

  return url;
}
