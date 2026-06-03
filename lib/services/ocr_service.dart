import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Scans an image file and attempts to extract an expiry date.
  Future<DateTime?> extractExpiryDate(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _textRecognizer.processImage(inputImage);

    final fullText = recognizedText.text;
    return _parseExpiryDate(fullText);
  }

  DateTime? _parseExpiryDate(String text) {
    // Clean up text
    final cleanText = text.toUpperCase().replaceAll('\n', ' ');

    // Look for common expiry date patterns
    // Patterns: MM/YYYY, MM/DD/YYYY, DD/MM/YYYY, YYYY-MM-DD, "EXP MM/YY", etc.
    final patterns = [
      // EXP or BEST BEFORE followed by date
      RegExp(r'(?:EXP|EXPIRY|EXPIRATION|BEST BEFORE|BB|USE BY|USE BEFORE)[:\s.]*(\d{1,2}[\/\-\.]\d{1,2}[\/\-\.]\d{2,4})'),
      RegExp(r'(?:EXP|EXPIRY|EXPIRATION|BEST BEFORE|BB|USE BY)[:\s.]*(\d{1,2}[\/\-\.]\d{4})'),
      // Plain date formats
      RegExp(r'\b(\d{2}[\/\-]\d{2}[\/\-]\d{4})\b'),
      RegExp(r'\b(\d{4}[\/\-]\d{2}[\/\-]\d{2})\b'),
      RegExp(r'\b(\d{2}[\/\-]\d{4})\b'),
      // Month name formats
      RegExp(r'(?:JAN|FEB|MAR|APR|MAY|JUN|JUL|AUG|SEP|OCT|NOV|DEC)\s*\d{4}'),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(cleanText);
      if (match != null) {
        final dateStr = match.group(1) ?? match.group(0) ?? '';
        final parsed = _tryParseDate(dateStr);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  DateTime? _tryParseDate(String dateStr) {
    dateStr = dateStr.trim();

    // Try various formats
    final formats = [
      _parseDMY,
      _parseMDY,
      _parseYMD,
      _parseMY,
    ];

    for (final parser in formats) {
      try {
        final result = parser(dateStr);
        if (result != null) return result;
      } catch (_) {}
    }
    return null;
  }

  DateTime? _parseDMY(String s) {
    final parts = s.split(RegExp(r'[\/\-\.]'));
    if (parts.length == 3) {
      final d = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      var y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null) {
        if (y < 100) y += 2000;
        if (d <= 31 && m <= 12) return DateTime(y, m, d);
      }
    }
    return null;
  }

  DateTime? _parseMDY(String s) {
    final parts = s.split(RegExp(r'[\/\-\.]'));
    if (parts.length == 3) {
      final m = int.tryParse(parts[0]);
      final d = int.tryParse(parts[1]);
      var y = int.tryParse(parts[2]);
      if (d != null && m != null && y != null) {
        if (y < 100) y += 2000;
        if (d <= 31 && m <= 12) return DateTime(y, m, d);
      }
    }
    return null;
  }

  DateTime? _parseYMD(String s) {
    final parts = s.split(RegExp(r'[\/\-\.]'));
    if (parts.length == 3) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      final d = int.tryParse(parts[2]);
      if (d != null && m != null && y != null && y > 1000) {
        if (d <= 31 && m <= 12) return DateTime(y, m, d);
      }
    }
    return null;
  }

  DateTime? _parseMY(String s) {
    final parts = s.split(RegExp(r'[\/\-\.]'));
    if (parts.length == 2) {
      var m = int.tryParse(parts[0]);
      var y = int.tryParse(parts[1]);
      if (m != null && y != null) {
        if (y < 100) y += 2000;
        if (m <= 12) return DateTime(y, m, 1);
      }
    }
    return null;
  }

  Future<String> extractAllText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    return recognizedText.text;
  }

  void dispose() {
    _textRecognizer.close();
  }
}
