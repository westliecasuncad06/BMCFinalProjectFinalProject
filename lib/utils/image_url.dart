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
    // Force https to avoid mixed-content errors on web
    final scheme = (parsed.scheme == 'http') ? 'https' : parsed.scheme;

    // Keep existing query intact; only ensure path/fragment encoding is valid.
    cleaned = Uri(
      scheme: scheme,
      userInfo: parsed.userInfo,
      host: parsed.host,
      port: parsed.hasPort ? parsed.port : null,
      pathSegments: parsed.pathSegments, // Keeps segments encoded properly
      query: parsed.query.isEmpty ? null : parsed.query,
      fragment: parsed.fragment.isEmpty ? null : parsed.fragment,
    ).toString();

    // 3a) Some popular sites block cross-origin image use with CanvasKit on web.
    //     When running on web, proxy a few known hosts through images.weserv.nl
    //     to obtain CORS-friendly images without changing app logic or data.
    if (kIsWeb) {
      cleaned = _maybeProxyForWeb(cleaned);
    }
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

    // Pattern: uc?id=<ID> or uc?export=download&id=<ID>
    if (parsed.path.contains('/uc')) {
      final qId = parsed.queryParameters['id'];
      if (qId != null && qId.isNotEmpty) {
        return 'https://drive.google.com/thumbnail?id=$qId&sz=w1000';
      }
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

  // If already a thumbnail URL, make sure size is present
  if (url.contains('drive.google.com/thumbnail') && !url.contains('sz=')) {
    final sep = url.contains('?') ? '&' : '?';
    return '${url}${sep}sz=w1000';
  }

  return url;
}

/// For Flutter Web (CanvasKit), some hosts serve images without the CORS headers
/// required for drawing to canvas, resulting in blank images. This helper routes
/// a short allowlist of known hosts through a CORS-friendly image proxy.
String _maybeProxyForWeb(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null) return url;

  // Hosts observed in production that often block cross-origin image usage.
  const blockedHosts = <String>{
    'assets.epicurious.com',
    'www.internationaldessertsblog.com',
    'internationaldessertsblog.com',
    'images.ctfassets.net',
  };

  if (!blockedHosts.contains(uri.host)) return url;

  // Build weserv param using scheme-less form; prefix with ssl: for https
  final schemeLess = StringBuffer()
    ..write(uri.host)
    ..write(uri.hasPort ? ':${uri.port}' : '')
    ..write(uri.path)
    ..write(uri.hasQuery ? '?${uri.query}' : '');

  final param = (uri.scheme == 'https') ? 'ssl:${schemeLess.toString()}' : schemeLess.toString();
  final encoded = Uri.encodeComponent(param);
  return 'https://images.weserv.nl/?url=$encoded';
}
