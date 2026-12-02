/// Utilitas ekstraksi informasi transaksi otomatis dari teks notifikasi atau resi bank/e-wallet.
library;

import 'tables.dart';

/// Parser utilitas teks untuk mendeteksi nominal, sumber aplikasi, dan kategori dari teks yang dibagikan pengguna.
class TransactionParser {
  /// Batas panjang teks masukan untuk mencegah CPU/memory exhaustion dari Intent eksternal.
  static const int maxInputLength = 4096;

  /// Batas nominal aman (selaras dengan AppDatabase._maxSafeAmount: 999.999.999.999).
  static const int maxSafeAmount = 999999999999;

  static final RegExp _idrRegex = RegExp(
    r'(?:Rp|IDR)[ \t]*([0-9]{1,3}(?:\.[0-9]{3})+(?:,[0-9]{1,2})?|[0-9]+(?:,[0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _globalRegex = RegExp(
    r'(?:USD|EUR|GBP|SGD|MYR|JPY|S\$|RM|\$|€|£|¥)[ \t]*([0-9]{1,3}(?:,[0-9]{3})+(?:\.[0-9]{1,2})?|[0-9]{1,3}(?:\.[0-9]{3})+(?:,[0-9]{1,2})?|[0-9]+(?:[.,][0-9]{1,2})?)',
    caseSensitive: false,
  );

  static final RegExp _dateStripRegex = RegExp(r'\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b');
  static final RegExp _timeStripRegex = RegExp(r'\b\d{1,2}:\d{2}(?::\d{2})?\b');
  static final RegExp _bareAmountRegex = RegExp(
    r'(?<![0-9A-Za-z])([0-9]{1,3}(?:\.[0-9]{3})+(?:,[0-9]{1,2})?|[0-9]{1,3}(?:,[0-9]{3})+(?:\.[0-9]{1,2})?|[0-9]{4,9})(?![0-9A-Za-z])',
  );

  static final RegExp _excludedLineRegex = RegExp(
    r'\b(sub[ \t]*total|subtotal|admin|biaya[ \t]*(?:admin|layanan|jasa)|diskon|discount|potongan|ppn|pajak|tax|kembalian|kembali|change|cashback|saldo|balance)\b',
    caseSensitive: false,
  );

  static final List<RegExp> _receiptTiers = [
    RegExp(
      r'\b(grand[ \t]*total|total[ \t]*bayar|total[ \t]*pembayaran|total[ \t]*transaksi|total[ \t]*tagihan|jumlah[ \t]*bayar|total[ \t]*amount)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(total|nominal|jumlah|amount|sebesar)\b',
      caseSensitive: false,
    ),
  ];

  /// Regex linear-time (tanpa backtracking kuadratik): mewajibkan awalan non-spasi
  /// `[A-Za-z0-9]` setelah pemisah `[ \t]+` sehingga tidak ada tumpang tindih whitespace.
  static final RegExp _merchantNoteRegex = RegExp(
    r'\b(?:di|ke|merchant|pembayaran)[ \t]+([A-Za-z0-9][A-Za-z0-9 \t.\-_&]{2,29}?)(?=[ \t]+(?:berhasil|sukses|sebesar)\b|\.|[\r\n]|$)',
    caseSensitive: false,
  );

  static String _boundInput(String text) =>
      text.length > maxInputLength ? text.substring(0, maxInputLength) : text;

  static int? _parseSafeAmount(String rawDigits) {
    final parsed = int.tryParse(rawDigits.trim());
    if (parsed == null || parsed <= 0 || parsed > maxSafeAmount) return null;
    return parsed;
  }

  /// Ekstrak nominal uang dari teks Rupiah (`Rp 25.000`, `IDR 50.000`) maupun
  /// mata uang global (`$25`, `USD 1,250.00`, `EUR 120`, `RM 50`, `S$15`, `£20`, `¥1,500`).
  static int? extractAmount(String text) {
    final safeText = _boundInput(text);
    final idrMatch = _idrRegex.firstMatch(safeText);
    if (idrMatch != null) {
      var numStr = idrMatch.group(1)!;
      if (numStr.contains(',')) {
        numStr = numStr.split(',')[0];
      }
      numStr = numStr.replaceAll('.', '').trim();
      return _parseSafeAmount(numStr);
    }

    final globalMatch = _globalRegex.firstMatch(safeText);
    if (globalMatch == null) return null;

    var numStr = globalMatch.group(1)!;
    if (numStr.contains(',') && numStr.contains('.')) {
      if (numStr.lastIndexOf('.') > numStr.lastIndexOf(',')) {
        numStr = numStr.split('.')[0].replaceAll(',', '');
      } else {
        numStr = numStr.split(',')[0].replaceAll('.', '');
      }
    } else if (numStr.contains('.')) {
      final parts = numStr.split('.');
      if (parts.length == 2 && parts[1].length <= 2) {
        numStr = parts[0];
      } else {
        numStr = numStr.replaceAll('.', '');
      }
    } else if (numStr.contains(',')) {
      final parts = numStr.split(',');
      if (parts.length == 2 && parts[1].length <= 2) {
        numStr = parts[0];
      } else {
        numStr = numStr.replaceAll(',', '');
      }
    }
    return _parseSafeAmount(numStr);
  }

  /// Ekstrak angka nominal tanpa prefix mata uang dari satu baris struk (misal `45.000` atau `45,000.00`).
  static int? _extractBareAmountFromLine(String line) {
    final cleaned = line
        .replaceAll(_dateStripRegex, ' ')
        .replaceAll(_timeStripRegex, ' ');

    final match = _bareAmountRegex.firstMatch(cleaned);
    if (match == null) return null;

    var numStr = match.group(1)!;
    if (numStr.contains(',') && numStr.contains('.')) {
      if (numStr.lastIndexOf('.') > numStr.lastIndexOf(',')) {
        numStr = numStr.split('.')[0].replaceAll(',', '');
      } else {
        numStr = numStr.split(',')[0].replaceAll('.', '');
      }
    } else if (numStr.contains('.')) {
      final parts = numStr.split('.');
      if (parts.length == 2 && parts[1].length <= 2) {
        numStr = parts[0];
      } else {
        numStr = numStr.replaceAll('.', '');
      }
    } else if (numStr.contains(',')) {
      final parts = numStr.split(',');
      if (parts.length == 2 && parts[1].length <= 2) {
        numStr = parts[0];
      } else {
        numStr = numStr.replaceAll(',', '');
      }
    }
    return _parseSafeAmount(numStr);
  }

  /// Ekstrak nominal utama dari teks hasil OCR struk dengan memprioritaskan baris Total/Nominal.
  static int? extractReceiptAmount(String text) {
    final safeText = _boundInput(text);
    final lines = safeText
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .take(200)
        .toList();

    for (final tier in _receiptTiers) {
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (!tier.hasMatch(line) || _excludedLineRegex.hasMatch(line)) continue;

        final amount = extractAmount(line) ?? _extractBareAmountFromLine(line);
        if (amount != null && amount > 0) return amount;

        // Pada struk dua kolom, angka sering terbaca di baris tepat di bawah label Total.
        if (i + 1 < lines.length && !_excludedLineRegex.hasMatch(lines[i + 1])) {
          final nextAmount =
              extractAmount(lines[i + 1]) ??
              _extractBareAmountFromLine(lines[i + 1]);
          if (nextAmount != null && nextAmount > 0) return nextAmount;
        }
      }
    }

    return extractAmount(safeText);
  }

  /// Deteksi nama aplikasi bank/e-wallet berdasarkan teks.
  static String detectSourceApp(String text, {String? packageName, String? title}) {
    final lower = '${title ?? ''} $text ${packageName ?? ''}'.toLowerCase();

    if (lower.contains('gopay') || lower.contains('gojek')) return 'GoPay';
    if (lower.contains('bca') || lower.contains('mybca')) return 'BCA';
    if (lower.contains('mandiri') || lower.contains('livin')) return "Livin' Mandiri";
    if (lower.contains('brimo') || lower.contains('bri')) return 'BRImo';
    if (lower.contains('dana')) return 'DANA';
    if (lower.contains('ovo')) return 'OVO';
    if (lower.contains('shopeepay') || lower.contains('shopee')) return 'ShopeePay';
    if (lower.contains('bni')) return 'BNI Mobile';

    return 'Bank / E-Wallet';
  }

  /// Deteksi tipe transaksi (Pemasukan vs Pengeluaran).
  static TxType detectType(String text) {
    final lower = text.toLowerCase();

    if (lower.contains('masuk') ||
        lower.contains('menerima') ||
        lower.contains('received') ||
        lower.contains('terima uang') ||
        lower.contains('transfer masuk') ||
        lower.contains('top up berhasil') ||
        lower.contains('kredit')) {
      return TxType.income;
    }

    return TxType.expense;
  }

  /// Menebak kategori pengeluaran berdasarkan nama toko/merchant atau kata kunci.
  static (String id, String name)? suggestCategory(String text, TxType type) {
    if (type == TxType.income) {
      return ('cat-inc-other', 'Other');
    }

    final lower = text.toLowerCase();

    // Makanan & Minuman
    if (lower.contains('kopi') ||
        lower.contains('coffee') ||
        lower.contains('cafe') ||
        lower.contains('kafe') ||
        lower.contains('resto') ||
        lower.contains('makan') ||
        lower.contains('food') ||
        lower.contains('gofood') ||
        lower.contains('shopeefood') ||
        lower.contains('grabfood') ||
        lower.contains('bakso') ||
        lower.contains('ayam') ||
        lower.contains('mie') ||
        lower.contains('boba') ||
        lower.contains('tea') ||
        lower.contains('martabak') ||
        lower.contains('burger') ||
        lower.contains('pizza')) {
      return ('cat-exp-food', 'Food & Drinks');
    }

    // Transportasi
    if (lower.contains('goride') ||
        lower.contains('gocar') ||
        lower.contains('grabride') ||
        lower.contains('grabcar') ||
        lower.contains('grab') ||
        lower.contains('gojek') ||
        lower.contains('ojek') ||
        lower.contains('taksi') ||
        lower.contains('taxi') ||
        lower.contains('bensin') ||
        lower.contains('spbu') ||
        lower.contains('pertamina') ||
        lower.contains('shell') ||
        lower.contains('tol') ||
        lower.contains('parkir') ||
        lower.contains('kereta') ||
        lower.contains('krl') ||
        lower.contains('mrt')) {
      return ('cat-exp-transport', 'Transport');
    }

    // Belanja & Kebutuhan
    if (lower.contains('indomaret') ||
        lower.contains('alfamart') ||
        lower.contains('alfamidi') ||
        lower.contains('superindo') ||
        lower.contains('shopee') ||
        lower.contains('tokopedia') ||
        lower.contains('lazada') ||
        lower.contains('belanja') ||
        lower.contains('mart')) {
      return ('cat-exp-shopping', 'Shopping');
    }

    // Tagihan & Rumah Tangga
    if (lower.contains('pln') ||
        lower.contains('listrik') ||
        lower.contains('pdam') ||
        lower.contains('air') ||
        lower.contains('wifi') ||
        lower.contains('indihome') ||
        lower.contains('biznet') ||
        lower.contains('bpjs') ||
        lower.contains('kos') ||
        lower.contains('kontrakan') ||
        lower.contains('tagihan')) {
      return ('cat-exp-housing', 'Rent & Bills');
    }

    // Hiburan
    if (lower.contains('cinema') ||
        lower.contains('xxi') ||
        lower.contains('cgv') ||
        lower.contains('bioskop') ||
        lower.contains('netflix') ||
        lower.contains('spotify') ||
        lower.contains('game') ||
        lower.contains('steam') ||
        lower.contains('playstation')) {
      return ('cat-exp-fun', 'Entertainment');
    }

    // Kesehatan
    if (lower.contains('apotek') ||
        lower.contains('kimia farma') ||
        lower.contains('k24') ||
        lower.contains('obat') ||
        lower.contains('dokter') ||
        lower.contains('klinik') ||
        lower.contains('rs') ||
        lower.contains('rumah sakit')) {
      return ('cat-exp-health', 'Health');
    }

    return ('cat-exp-other', 'Other');
  }

  /// Ekstrak nama merchant atau catatan singkat dari teks (bebas ReDoS).
  static String extractMerchantNote(String text, String sourceApp) {
    final safeText = _boundInput(text);
    final match = _merchantNoteRegex.firstMatch(safeText);

    if (match != null && match.group(1) != null) {
      final merchant = match.group(1)!.trim();
      if (merchant.isNotEmpty && merchant.length > 2) {
        return merchant;
      }
    }

    return 'Transaksi $sourceApp';
  }

  /// Paket ekstraksi lengkap dari teks Share Intent untuk pra-isi form transaksi.
  static ({
    int? amount,
    TxType type,
    String? categoryId,
    String sourceApp,
    String note,
  }) parseSharedText(String text) => _parseText(text, isReceipt: false);

  /// Paket ekstraksi lengkap dari teks hasil OCR gambar struk.
  static ({
    int? amount,
    TxType type,
    String? categoryId,
    String sourceApp,
    String note,
  }) parseReceiptText(String text) => _parseText(text, isReceipt: true);

  static ({
    int? amount,
    TxType type,
    String? categoryId,
    String sourceApp,
    String note,
  }) _parseText(String text, {required bool isReceipt}) {
    final safeText = _boundInput(text);
    final amount =
        isReceipt ? extractReceiptAmount(safeText) : extractAmount(safeText);
    final sourceApp = detectSourceApp(safeText);
    final type = detectType(safeText);
    final categoryId = suggestCategory(safeText, type)?.$1;
    final merchant = extractMerchantNote(safeText, sourceApp);
    final isGenericFallback = merchant == 'Transaksi $sourceApp';
    final note = isGenericFallback
        ? (isReceipt && sourceApp == 'Bank / E-Wallet' ? 'Receipt' : merchant)
        : (sourceApp != 'Bank / E-Wallet' &&
                !merchant.toLowerCase().contains(sourceApp.toLowerCase())
            ? '[$sourceApp] $merchant'
            : merchant);

    return (
      amount: amount,
      type: type,
      categoryId: categoryId,
      sourceApp: sourceApp,
      note: note,
    );
  }
}
