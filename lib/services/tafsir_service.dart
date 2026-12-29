import 'dart:convert';
import 'dart:io';

import 'package:quran/quran.dart' as quran;
import 'package:shared_preferences/shared_preferences.dart';

/// خدمة جلب وتخزين تفسير ابن كثير (عربي) + رابط التلاوة بصوت الشيخ مشاري العفاسي لكل آية.
class TafsirService {
  TafsirService._();

  static const _kCachePrefix = 'tafsir_ibn_kathir_v1_';

  /// حساب الرقم التراكمي للآية في المصحف (1..6236) لجلب التلاوة الدقيقة بصوت الشيخ العفاسي.
  static int globalAyahNumber(int surah, int ayah) {
    var total = 0;
    for (var s = 1; s < surah; s++) {
      total += quran.getVerseCount(s);
    }
    return total + ayah;
  }

  /// رابط التلاوة الرسمية للآية الواحدة بصوت الشيخ مشاري راشد العفاسي.
  static String ayahAudioUrl(int surah, int ayah) {
    final g = globalAyahNumber(surah, ayah);
    return 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/$g.mp3';
  }

  /// جلب تفسير ابن كثير للآية (مع تخزين محلي للعمل لاحقاً بدون إنترنت).
  static Future<String> fetchIbnKathir(int surah, int ayah) async {
    final cacheKey = '$_kCachePrefix${surah}_$ayah';
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(cacheKey);
    if (cached != null && cached.trim().isNotEmpty) {
      return cached;
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      // المورد رقم 14 في واجهة Quran.com الرسمية هو «تفسير ابن كثير» بالعربية
      final uri = Uri.parse(
        'https://api.quran.com/api/v4/tafsirs/14/by_ayah/$surah:$ayah',
      );
      final req = await client.getUrl(uri);
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final body = await res.transform(utf8.decoder).join();
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final tafsirObj = decoded['tafsir'] as Map<String, dynamic>?;
      final rawHtml = (tafsirObj?['text'] as String?) ?? '';
      final clean = _cleanHtml(rawHtml);
      if (clean.isNotEmpty) {
        await prefs.setString(cacheKey, clean);
        return clean;
      }
      return 'لم يتوفر نص التفسير لهذه الآية حالياً.';
    } finally {
      client.close(force: true);
    }
  }

  static String _cleanHtml(String html) {
    return html
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
        .replaceAll(RegExp(r'<h[1-6][^>]*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</h[1-6]>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }
}
