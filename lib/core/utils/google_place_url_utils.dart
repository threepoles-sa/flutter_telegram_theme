import 'package:dio/dio.dart';

class GooglePlaceUrlUtils {
  /// Parses any Google Maps URL to find the best possible search term.
  /// Returns a map with 'type' and 'value' keys.
  /// Types: 'place_id', 'name', 'cid'
  static Future<Map<String, String>?> parseUrl(String url) async {
    String longUrl = url;
    String? scrapedName;

    // A. Unshorten & Scrape Title (for short URLs)
    if (_isShortUrl(url)) {
      final result = await _resolveShortUrlAndScrapeTitle(url);
      if (result['url'] != null) {
        longUrl = result['url']!;
        scrapedName = result['title'];
      }
    }

    // B. Priority 1: Place ID (Best - ChIJ format)
    final placeId = _extractPlaceId(longUrl);
    if (placeId != null) {
      return {'type': 'place_id', 'value': placeId};
    }

    // C. Priority 2: Scraped Name from page title (High Reliability)
    if (scrapedName != null && scrapedName.isNotEmpty) {
      return {'type': 'name', 'value': scrapedName};
    }

    // D. Priority 3: Name from URL path (e.g., /place/Salon+Name+Here/)
    // This is more reliable than CID since Google Places API doesn't support CID lookup
    final name = extractName(longUrl);
    if (name != null && name.isNotEmpty) {
      return {'type': 'name', 'value': name};
    }

    // E. Priority 4: CID (kept for compatibility, but rarely works with Places API)
    final cid = _extractCid(longUrl);
    if (cid != null) {
      return {'type': 'cid', 'value': cid};
    }

    return null;
  }

  static Future<Map<String, String?>> _resolveShortUrlAndScrapeTitle(
    String shortUrl,
  ) async {
    try {
      final dio = Dio();
      dio.options.followRedirects = true;
      dio.options.maxRedirects = 10;
      dio.options.validateStatus = (status) => status != null && status < 500;
      dio.options.headers = {
        'User-Agent':
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        'Accept':
            'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
        'Accept-Language': 'en-US,en;q=0.5',
      };

      final response = await dio.get(shortUrl);
      String? finalUrl = response.realUri.toString();
      String? titleName;

      // Try to extract name from the HTML title
      final String htmlBody = response.data.toString();

      // Pattern 1: Standard title tag
      final titleMatch = RegExp(
        r'<title>([^<]+)</title>',
        caseSensitive: false,
      ).firstMatch(htmlBody);

      if (titleMatch != null) {
        String fullTitle = titleMatch.group(1) ?? "";
        // Clean up the title - remove "Google Maps" suffix and common patterns
        titleName = fullTitle
            .replaceAll(RegExp(r'\s*[-–—·•]\s*Google Maps\s*$'), '')
            .replaceAll(RegExp(r'\s*[-–—·•]\s*خرائط Google\s*$'), '')
            .replaceAll(' - Google Maps', '')
            .replaceAll(' · Google Maps', '')
            .trim();

        // If the title is just "Google Maps" or similar, discard it
        if (titleName == "Google Maps" ||
            titleName.isEmpty ||
            titleName.contains("خرائط") ||
            titleName.length < 3) {
          titleName = null;
        }
      }

      // If title scraping failed, try to extract name from the resolved URL
      if (titleName == null) {
        titleName = extractName(finalUrl);
      }

      return {'url': finalUrl, 'title': titleName};
    } catch (e) {
      return {'url': null, 'title': null};
    }
  }

  static bool _isShortUrl(String url) {
    final lowercaseUrl = url.toLowerCase();
    return lowercaseUrl.contains('goo.gl') ||
        lowercaseUrl.contains('g.co') ||
        lowercaseUrl.contains('bit.ly') ||
        lowercaseUrl.contains('maps.app.goo.gl');
  }

  /// Extracts Place ID (ChIJ format) from various URL patterns
  static String? _extractPlaceId(String url) {
    // Pattern 1: query_place_id parameter (e.g., ?query_place_id=ChIJ...)
    final queryPlaceIdMatch = RegExp(
      r'[?&]query_place_id=([^&]+)',
    ).firstMatch(url);
    if (queryPlaceIdMatch != null) {
      final value = Uri.decodeComponent(queryPlaceIdMatch.group(1)!);
      if (value.startsWith('ChIJ')) return value;
    }

    // Pattern 2: place_id parameter (e.g., ?place_id=ChIJ... or ?q=place_id:ChIJ...)
    final placeIdParamMatch = RegExp(
      r'[?&]place_id=([^&]+)',
    ).firstMatch(url);
    if (placeIdParamMatch != null) {
      final value = Uri.decodeComponent(placeIdParamMatch.group(1)!);
      if (value.startsWith('ChIJ')) return value;
    }

    // Pattern 3: place_id in query (e.g., ?q=place_id:ChIJ...)
    final placeIdQueryMatch = RegExp(
      r'[?&]q=place_id[:%]([^&]+)',
    ).firstMatch(url);
    if (placeIdQueryMatch != null) {
      final value = Uri.decodeComponent(placeIdQueryMatch.group(1)!);
      if (value.startsWith('ChIJ')) return value;
    }

    // Pattern 4: Place ID in URL path (e.g., /place/ChIJ.../data=...)
    final pathMatch = RegExp(r'/place/(ChIJ[^/]+)').firstMatch(url);
    if (pathMatch != null) return pathMatch.group(1);

    // Pattern 5: Place ID in data parameter (e.g., !1sChIJ...)
    final dataMatch = RegExp(r'!1s(ChIJ[^!]+)').firstMatch(url);
    if (dataMatch != null) return dataMatch.group(1);

    return null;
  }

  /// Extracts CID (Customer ID) from URL - Note: CID lookups often fail with Places API
  static String? _extractCid(String url) {
    // Pattern 1: Hex format in data parameter (e.g., !1s0x89aa:0xa30d...)
    final hexMatch = RegExp(r'!1s0x[0-9a-f]+:(0x[0-9a-f]+)').firstMatch(url);
    if (hexMatch != null) return hexMatch.group(1);

    // Pattern 2: CID query parameter (e.g., ?cid=1234567890)
    final cidMatch = RegExp(r'[?&]cid=(\d+)').firstMatch(url);
    if (cidMatch != null) return 'cid:${cidMatch.group(1)}';

    return null;
  }

  /// Extracts place name from URL path (e.g., /place/Salon+Name+Here/)
  static String? extractName(String url) {
    try {
      // Pattern: /place/Name+Here/ or /place/Name+Here/@coordinates
      final match = RegExp(r'/place/([^/@]+)').firstMatch(url);
      if (match != null) {
        String decoded = Uri.decodeComponent(match.group(1)!);
        // Replace + with space (URL encoding for spaces)
        decoded = decoded.replaceAll('+', ' ');
        // Clean up any remaining encoding artifacts
        decoded = decoded.replaceAll('%20', ' ');

        // Remove common suffixes like pipe-separated text or dash-separated
        if (decoded.contains('|')) decoded = decoded.split('|').first;
        if (decoded.contains(' - ')) decoded = decoded.split(' - ').first;

        decoded = decoded.trim();

        // Validate it's a reasonable name (not coordinates or IDs)
        if (decoded.isEmpty ||
            decoded.startsWith('ChIJ') ||
            decoded.startsWith('0x') ||
            RegExp(r'^[\d.,-]+$').hasMatch(decoded)) {
          return null;
        }

        return decoded;
      }
    } catch (_) {}
    return null;
  }

  /// Converts a Place ID to a displayable Google Maps URL
  static String placeIdToUrl(String placeId) {
    return 'https://www.google.com/maps/place/?q=place_id:$placeId';
  }

  /// Extracts the raw Place ID from a Google Maps URL.
  /// Returns the Place ID (ChIJ...) or the original string if no Place ID found.
  /// This is the reverse operation of [placeIdToUrl].
  static String urlToPlaceId(String urlOrPlaceId) {
    // If it's already a raw Place ID, return as-is
    if (urlOrPlaceId.startsWith('ChIJ')) {
      return urlOrPlaceId;
    }

    // Try to extract from URL
    final String? extracted = _extractPlaceId(urlOrPlaceId);
    return extracted ?? urlOrPlaceId;
  }

  /// Compares salon name with place name using fuzzy matching
  static bool namesMatch(String salonName, String placeName) {
    if (salonName.isEmpty || placeName.isEmpty) return false;
    final String normalizedSalon = salonName.toLowerCase().trim();
    final String normalizedPlace = placeName.toLowerCase().trim();

    // Exact match
    if (normalizedSalon == normalizedPlace) return true;

    // Contains match (either direction)
    if (normalizedSalon.contains(normalizedPlace) ||
        normalizedPlace.contains(normalizedSalon)) {
      return true;
    }

    // Fuzzy match with Levenshtein distance
    final double similarity = _calculateSimilarity(
      normalizedSalon,
      normalizedPlace,
    );
    return similarity >= 0.7;
  }

  static double _calculateSimilarity(String s1, String s2) {
    if (s1.isEmpty && s2.isEmpty) return 1.0;
    if (s1.isEmpty || s2.isEmpty) return 0.0;
    final int maxLength = s1.length > s2.length ? s1.length : s2.length;
    final int distance = _levenshteinDistance(s1, s2);
    return 1.0 - (distance / maxLength);
  }

  static int _levenshteinDistance(String s1, String s2) {
    if (s1 == s2) return 0;
    if (s1.isEmpty) return s2.length;
    if (s2.isEmpty) return s1.length;
    List<int> v0 = List<int>.generate(s2.length + 1, (int i) => i);
    List<int> v1 = List<int>.filled(s2.length + 1, 0);
    for (int i = 0; i < s1.length; i++) {
      v1[0] = i + 1;
      for (int j = 0; j < s2.length; j++) {
        final int cost = s1[i] == s2[j] ? 0 : 1;
        v1[j + 1] = _min3(v1[j] + 1, v0[j + 1] + 1, v0[j] + cost);
      }
      final List<int> temp = v0;
      v0 = v1;
      v1 = temp;
    }
    return v0[s2.length];
  }

  static int _min3(int a, int b, int c) {
    if (a < b) return a < c ? a : c;
    return b < c ? b : c;
  }
}
