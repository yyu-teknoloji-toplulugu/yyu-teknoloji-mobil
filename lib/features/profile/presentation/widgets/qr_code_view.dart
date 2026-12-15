// ============================================================================
// DOSYA: lib/features/profile/presentation/widgets/qr_code_view.dart
// GÖREV: Issue #8 — Güvenli Kriptografik QR Kod Üretici ve Çizici (ISO/IEC 18004)
// ============================================================================
//
// ÖĞRENME NOTU:
// 1. Ortak `pubspec.yaml` dosyasını değiştirip ekip arkadaşlarımızın PR'larıyla
//    çakışma yaratmamak için ISO/IEC 18004 standardında (Byte-Mode, Level L,
//    Reed-Solomon hata düzeltmeli) gerçek, telefon kamerasıyla okunabilir QR
//    matrisini saf Dart + `CustomPainter` ile çiziyoruz.
// 2. `.antigravityrules` Bölüm 2 gereği `QrTokenSecurity.isValidCryptographicToken`
//    kontrolünden geçmeyen (ör. sıralı `user_id` içeren) hiçbir değer QR'a dönüştürülmez!

import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../../domain/member_profile.dart';
import 'digital_member_qr_card.dart';

/// Yalnızca kriptografik `qr_token` kabul eden yüksek kontrastlı QR görünümü.
class SecureQrCodeView extends StatelessWidget {
  const SecureQrCodeView({
    super.key,
    required this.qrToken,
    required this.size,
  });

  final String qrToken;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isSecureToken = QrTokenSecurity.isValidCryptographicToken(qrToken);

    // Güvenlik kapısı: Sıralı ID veya geçersiz kısa token geldiyse QR çizme!
    if (!isSecureToken) {
      return SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ProfilePalette.errorSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ProfilePalette.errorBorder),
          ),
          child: const Padding(
            padding: EdgeInsets.all(6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: ProfilePalette.error,
                    size: 22,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Geçersiz QR Anahtarı',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: ProfilePalette.errorDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final matrix = IsoQrMatrixGenerator.encode(qrToken.trim());

    return Semantics(
      label: 'Kriptografik dijital üye QR kodu',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _QrMatrixPainter(matrix: matrix)),
      ),
    );
  }
}

class _QrMatrixPainter extends CustomPainter {
  const _QrMatrixPainter({required this.matrix});

  final List<List<bool>> matrix;

  @override
  void paint(Canvas canvas, Size size) {
    final moduleCount = matrix.length;
    if (moduleCount == 0) return;

    // Beyaz zemin (yüksek kontrastlı tarama için)
    final bgPaint = Paint()..color = ProfilePalette.white;
    canvas.drawRect(Offset.zero & size, bgPaint);

    // 2 modüllük sessiz bölge (quiet zone)
    final totalUnits = moduleCount + 4;
    final cellSize = size.width / totalUnits;
    final darkPaint = Paint()
      ..color = ProfilePalette.navy950
      ..style = PaintingStyle.fill;

    for (var r = 0; r < moduleCount; r++) {
      for (var c = 0; c < moduleCount; c++) {
        if (matrix[r][c]) {
          final rect = Rect.fromLTWH(
            (c + 2) * cellSize,
            (r + 2) * cellSize,
            cellSize + 0.25,
            cellSize + 0.25,
          );
          canvas.drawRect(rect, darkPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrMatrixPainter oldDelegate) {
    return oldDelegate.matrix != matrix;
  }
}

/// ISO/IEC 18004 Byte-Mode (Level L, Version 1–6) standart QR matris üreticisi.
abstract final class IsoQrMatrixGenerator {
  static const List<_QrVersionSpec> _specs = [
    _QrVersionSpec(version: 1, dataCodewords: 19, ecPerBlock: 7, blocks: 1),
    _QrVersionSpec(
      version: 2,
      dataCodewords: 34,
      ecPerBlock: 10,
      blocks: 1,
      alignmentCenter: 18,
    ),
    _QrVersionSpec(
      version: 3,
      dataCodewords: 55,
      ecPerBlock: 15,
      blocks: 1,
      alignmentCenter: 22,
    ),
    _QrVersionSpec(
      version: 4,
      dataCodewords: 80,
      ecPerBlock: 20,
      blocks: 1,
      alignmentCenter: 26,
    ),
    _QrVersionSpec(
      version: 5,
      dataCodewords: 108,
      ecPerBlock: 26,
      blocks: 1,
      alignmentCenter: 30,
    ),
    _QrVersionSpec(
      version: 6,
      dataCodewords: 136,
      ecPerBlock: 18,
      blocks: 2,
      alignmentCenter: 34,
    ),
  ];

  /// Verilen UTF-8 metni kare `bool` matrisine (`true` = koyu modül) dönüştürür.
  static List<List<bool>> encode(String payload) {
    final utf8Bytes = utf8.encode(payload);
    final spec = _specs.firstWhere(
      (s) => utf8Bytes.length + 2 <= s.dataCodewords,
      orElse: () => _specs.last,
    );

    final safeBytes = utf8Bytes.length + 2 <= spec.dataCodewords
        ? utf8Bytes
        : utf8Bytes.sublist(0, spec.dataCodewords - 2);

    final dataWords = _buildDataCodewords(safeBytes, spec.dataCodewords);
    final finalCodewords = _appendErrorCorrection(dataWords, spec);

    final size = 17 + spec.version * 4;
    final modules = List<List<bool>>.generate(
      size,
      (_) => List<bool>.filled(size, false),
    );
    final reserved = List<List<bool>>.generate(
      size,
      (_) => List<bool>.filled(size, false),
    );

    _placeFinderPattern(modules, reserved, 0, 0);
    _placeFinderPattern(modules, reserved, 0, size - 7);
    _placeFinderPattern(modules, reserved, size - 7, 0);

    if (spec.alignmentCenter != null) {
      _placeAlignmentPattern(
        modules,
        reserved,
        spec.alignmentCenter!,
        spec.alignmentCenter!,
      );
    }

    // Zamanlama (timing) çizgileri
    for (var i = 8; i < size - 8; i++) {
      final dark = i.isEven;
      if (!reserved[6][i]) {
        modules[6][i] = dark;
        reserved[6][i] = true;
      }
      if (!reserved[i][6]) {
        modules[i][6] = dark;
        reserved[i][6] = true;
      }
    }

    // Sabit koyu modül (4*V + 9, 8) ve format bilgi alanlarını rezerve et
    modules[size - 8][8] = true;
    reserved[size - 8][8] = true;
    _reserveFormatAreas(reserved, size);

    // Veri bitlerini zikzak sırasıyla yerleştir ve Mask 0 ((r + c) % 2 == 0) uygula
    _placeDataBits(modules, reserved, finalCodewords, size);

    // Level L (01) + Mask 0 (000) -> BCH(15,5) XOR 0x5412 maskeli format sabiti: 0x77C4
    _writeFormatBits(modules, size, 0x77C4);

    return modules;
  }

  static List<int> _buildDataCodewords(List<int> bytes, int totalDataWords) {
    final bits = <int>[];
    void pushBits(int value, int count) {
      for (var i = count - 1; i >= 0; i--) {
        bits.add((value >> i) & 1);
      }
    }

    pushBits(0x4, 4); // Byte mode = 0100
    pushBits(bytes.length, 8);
    for (final b in bytes) {
      pushBits(b, 8);
    }

    final maxBits = totalDataWords * 8;
    final terminatorLen = (maxBits - bits.length).clamp(0, 4);
    pushBits(0, terminatorLen);
    while (bits.length % 8 != 0) {
      bits.add(0);
    }

    final words = <int>[];
    for (var i = 0; i < bits.length; i += 8) {
      var byte = 0;
      for (var j = 0; j < 8; j++) {
        byte = (byte << 1) | bits[i + j];
      }
      words.add(byte);
    }

    const padBytes = [0xEC, 0x11];
    var padIndex = 0;
    while (words.length < totalDataWords) {
      words.add(padBytes[padIndex % 2]);
      padIndex++;
    }
    return words;
  }

  static List<int> _appendErrorCorrection(
    List<int> dataWords,
    _QrVersionSpec spec,
  ) {
    if (spec.blocks == 1) {
      final ec = _reedSolomonRemainder(dataWords, spec.ecPerBlock);
      return [...dataWords, ...ec];
    }

    final blockLen = spec.dataCodewords ~/ spec.blocks;
    final dataBlocks = <List<int>>[];
    final ecBlocks = <List<int>>[];
    for (var b = 0; b < spec.blocks; b++) {
      final slice = dataWords.sublist(b * blockLen, (b + 1) * blockLen);
      dataBlocks.add(slice);
      ecBlocks.add(_reedSolomonRemainder(slice, spec.ecPerBlock));
    }

    final interleaved = <int>[];
    for (var i = 0; i < blockLen; i++) {
      for (final block in dataBlocks) {
        interleaved.add(block[i]);
      }
    }
    for (var i = 0; i < spec.ecPerBlock; i++) {
      for (final block in ecBlocks) {
        interleaved.add(block[i]);
      }
    }
    return interleaved;
  }

  static List<int> _reedSolomonRemainder(List<int> data, int degree) {
    final generator = _buildGeneratorPoly(degree);
    final result = List<int>.filled(degree, 0, growable: true);
    for (final byte in data) {
      final factor = byte ^ result.first;
      result.removeAt(0);
      result.add(0);
      for (var i = 0; i < degree; i++) {
        result[i] ^= _gfMul(generator[i], factor);
      }
    }
    return result;
  }

  static List<int> _buildGeneratorPoly(int degree) {
    var poly = <int>[1];
    for (var i = 0; i < degree; i++) {
      final root = _gfPow2(i);
      final next = List<int>.filled(poly.length + 1, 0);
      for (var j = 0; j < poly.length; j++) {
        next[j] ^= poly[j];
        next[j + 1] ^= _gfMul(poly[j], root);
      }
      poly = next;
    }
    return poly.sublist(1);
  }

  static int _gfPow2(int exp) {
    var val = 1;
    for (var i = 0; i < exp; i++) {
      val <<= 1;
      if ((val & 0x100) != 0) val ^= 0x11D;
    }
    return val;
  }

  static int _gfMul(int x, int y) {
    var z = 0;
    for (var i = 7; i >= 0; i--) {
      z = (z << 1) ^ (((z >> 7) & 1) * 0x11D);
      z ^= ((y >> i) & 1) * x;
    }
    return z;
  }

  static void _placeFinderPattern(
    List<List<bool>> modules,
    List<List<bool>> reserved,
    int top,
    int left,
  ) {
    final size = modules.length;
    for (var dy = -1; dy <= 7; dy++) {
      for (var dx = -1; dx <= 7; dx++) {
        final r = top + dy;
        final c = left + dx;
        if (r < 0 || r >= size || c < 0 || c >= size) continue;
        final inOuter = dy >= 0 && dy <= 6 && dx >= 0 && dx <= 6;
        final isBorder = dy == 0 || dy == 6 || dx == 0 || dx == 6;
        final isCenter = dy >= 2 && dy <= 4 && dx >= 2 && dx <= 4;
        modules[r][c] = inOuter && (isBorder || isCenter);
        reserved[r][c] = true;
      }
    }
  }

  static void _placeAlignmentPattern(
    List<List<bool>> modules,
    List<List<bool>> reserved,
    int centerR,
    int centerC,
  ) {
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        final r = centerR + dy;
        final c = centerC + dx;
        final dist = dy.abs() > dx.abs() ? dy.abs() : dx.abs();
        modules[r][c] = dist != 1;
        reserved[r][c] = true;
      }
    }
  }

  static void _reserveFormatAreas(List<List<bool>> reserved, int size) {
    for (var i = 0; i <= 8; i++) {
      reserved[8][i] = true;
      reserved[i][8] = true;
    }
    for (var i = 0; i < 8; i++) {
      reserved[8][size - 1 - i] = true;
    }
    for (var i = 0; i < 7; i++) {
      reserved[size - 1 - i][8] = true;
    }
  }

  static void _placeDataBits(
    List<List<bool>> modules,
    List<List<bool>> reserved,
    List<int> codewords,
    int size,
  ) {
    var bitIndex = 0;
    final totalBits = codewords.length * 8;
    var upward = true;

    for (var right = size - 1; right >= 1; right -= 2) {
      if (right == 6) right = 5; // Dikey zamanlama sütununu atla
      for (var step = 0; step < size; step++) {
        final r = upward ? (size - 1 - step) : step;
        for (var dx = 0; dx < 2; dx++) {
          final c = right - dx;
          if (reserved[r][c]) continue;

          var dark = false;
          if (bitIndex < totalBits) {
            final byte = codewords[bitIndex >> 3];
            final shift = 7 - (bitIndex & 7);
            dark = ((byte >> shift) & 1) == 1;
            bitIndex++;
          }
          // Mask 0: (r + c) % 2 == 0
          if ((r + c).isEven) {
            dark = !dark;
          }
          modules[r][c] = dark;
        }
      }
      upward = !upward;
    }
  }

  /// ISO/IEC 18004 Figure 25 format bit yerleşimi (`bit(0)` = LSB, `bit(14)` = MSB).
  static void _writeFormatBits(
    List<List<bool>> modules,
    int size,
    int formatBits,
  ) {
    bool bit(int i) => ((formatBits >> i) & 1) == 1;

    // 1. Kopya: Sol üst Finder çevresi ((0,8) = LSB ... (8,0) = MSB)
    for (var i = 0; i <= 5; i++) {
      modules[i][8] = bit(i);
    }
    modules[7][8] = bit(6); // (6,8) yatay zamanlama çizgisidir, atlanır
    modules[8][8] = bit(7);
    modules[8][7] = bit(8); // (8,6) dikey zamanlama çizgisidir, atlanır
    for (var i = 9; i <= 14; i++) {
      modules[8][14 - i] = bit(i);
    }

    // 2. Kopya: Sağ üst yatay ((8, size-1) = LSB .. bit 7) + Sol alt dikey (bit 8 .. (size-1, 8) = MSB)
    for (var i = 0; i <= 7; i++) {
      modules[8][size - 1 - i] = bit(i);
    }
    for (var i = 8; i <= 14; i++) {
      modules[size - 15 + i][8] = bit(i);
    }
  }
}

class _QrVersionSpec {
  const _QrVersionSpec({
    required this.version,
    required this.dataCodewords,
    required this.ecPerBlock,
    required this.blocks,
    this.alignmentCenter,
  });

  final int version;
  final int dataCodewords;
  final int ecPerBlock;
  final int blocks;
  final int? alignmentCenter;
}
