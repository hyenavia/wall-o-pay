/// Layanan OCR on-device untuk mengekstrak teks dan nominal transaksi dari gambar struk secara offline.
library;

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import 'tables.dart' show TxType;
import 'transaction_parser.dart';

/// Hasil ekstraksi OCR dari gambar struk transaksi.
class ReceiptOcrResult {
  const ReceiptOcrResult({
    required this.rawText,
    this.amount,
    this.type,
    this.categoryId,
    this.note,
  });

  final String rawText;
  final int? amount;
  final TxType? type;
  final String? categoryId;
  final String? note;
}

/// Layanan OCR lokal menggunakan Google ML Kit Text Recognition (tanpa koneksi internet).
class ReceiptOcrService {
  @visibleForTesting
  static Future<String?> Function(String imagePath)? testTextExtractor;

  /// Membaca teks dari gambar struk di [imagePath] lalu mengekstrak nominal, tipe, kategori, dan catatan.
  static Future<ReceiptOcrResult?> parseReceiptImage(String imagePath) async {
    if (imagePath.isEmpty || !File(imagePath).existsSync()) return null;

    final rawText = await _recognizeText(imagePath);
    if (rawText == null || rawText.trim().isEmpty) return null;

    final parsed = TransactionParser.parseReceiptText(rawText);
    return ReceiptOcrResult(
      rawText: rawText,
      amount: parsed.amount,
      type: parsed.type,
      categoryId: parsed.categoryId,
      note: parsed.note,
    );
  }

  static Future<String?> _recognizeText(String imagePath) async {
    if (testTextExtractor != null) {
      return testTextExtractor!(imagePath);
    }

    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      return null;
    }

    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      return recognized.text;
    } catch (e) {
      debugPrint('[ReceiptOcrService] OCR failed: $e');
      return null;
    } finally {
      await recognizer.close();
    }
  }
}
