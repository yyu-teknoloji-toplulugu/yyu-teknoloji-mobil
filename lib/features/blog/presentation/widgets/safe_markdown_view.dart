// ============================================================================
// DOSYA: lib/features/blog/presentation/widgets/safe_markdown_view.dart
// GÖREV: Issue #10 — XSS / Ham HTML Korumalı Güvenli Markdown Okuyucu
// ============================================================================
//
// GÜVENLİK KURALI (`.antigravityrules` Bölüm 2):
// Sunucudan gelen Markdown veya metin içeriklerinde ham HTML/script çalıştırılmaz.
// `<script>...</script>`, `<iframe>`, `javascript:` şemaları temizlenir.

import 'package:material_ui/material_ui.dart';

class SafeMarkdownView extends StatelessWidget {
  const SafeMarkdownView({super.key, required this.markdown});

  final String markdown;

  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _navy950 = Color(0xFF071426);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _gray600 = Color(0xFF4E5D75);

  /// Ham HTML bloklarını ve `javascript:` linklerini temizler.
  static String sanitize(String raw) {
    var cleaned = raw.replaceAll(
      RegExp(r'<script[^>]*>.*?</script>', caseSensitive: false, dotAll: true),
      '',
    );
    cleaned = cleaned.replaceAll(RegExp(r'<[^>]+>'), '');
    cleaned = cleaned.replaceAll(
      RegExp(r'javascript:', caseSensitive: false),
      '',
    );
    return cleaned.trim();
  }

  @override
  Widget build(BuildContext context) {
    final safeText = sanitize(markdown);
    if (safeText.isEmpty) {
      return const Text(
        'Bu içerik için henüz metin eklenmemiş.',
        style: TextStyle(fontSize: 14, color: _gray600),
      );
    }

    final lines = safeText.split('\n');
    final widgets = <Widget>[];
    var inCodeBlock = false;
    final codeBuffer = <String>[];

    for (final rawLine in lines) {
      final line = rawLine.trimRight();

      if (line.trimLeft().startsWith('```')) {
        if (inCodeBlock) {
          widgets.add(_CodeBlock(code: codeBuffer.join('\n')));
          codeBuffer.clear();
          inCodeBlock = false;
        } else {
          inCodeBlock = true;
        }
        continue;
      }

      if (inCodeBlock) {
        codeBuffer.add(rawLine);
        continue;
      }

      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 10));
        continue;
      }

      if (line.startsWith('### ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Text(
              line.substring(4),
              style: const TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: _navy900,
              ),
            ),
          ),
        );
      } else if (line.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text(
              line.substring(3),
              style: const TextStyle(
                fontSize: 18.5,
                fontWeight: FontWeight.w800,
                color: _navy900,
              ),
            ),
          ),
        );
      } else if (line.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 6),
            child: Text(
              line.substring(2),
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: _navy900,
              ),
            ),
          ),
        );
      } else if (line.startsWith('> ')) {
        widgets.add(
          Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            decoration: const BoxDecoration(
              color: Color(0xFFE8F0FF),
              border: Border(left: BorderSide(color: _electric600, width: 3)),
            ),
            child: Text(
              line.substring(2),
              style: const TextStyle(
                fontSize: 14.5,
                fontStyle: FontStyle.italic,
                color: _navy900,
                height: 1.45,
              ),
            ),
          ),
        );
      } else if (line.startsWith('- ') || line.startsWith('* ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 3, bottom: 3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '•  ',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: _electric600,
                  ),
                ),
                Expanded(
                  child: Text(
                    line.substring(2),
                    style: const TextStyle(
                      fontSize: 15,
                      color: _gray600,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Text(
              line,
              style: const TextStyle(
                fontSize: 15,
                color: _gray600,
                height: 1.58,
              ),
            ),
          ),
        );
      }
    }

    if (inCodeBlock && codeBuffer.isNotEmpty) {
      widgets.add(_CodeBlock(code: codeBuffer.join('\n')));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SafeMarkdownView._navy950,
        borderRadius: BorderRadius.circular(12),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Text(
          code,
          style: const TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            color: Color(0xFFE8F0FF),
            height: 1.45,
          ),
        ),
      ),
    );
  }
}
