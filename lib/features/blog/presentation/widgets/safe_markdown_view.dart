import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Harici linklerin yalnızca güvenli `http`/`https` şemasına sahip olduğunu doğrular.
bool isSafeExternalUrl(String rawUrl) {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) return false;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) return false;
  final scheme = uri.scheme.toLowerCase();
  return scheme == 'https' || scheme == 'http';
}

/// Ham HTML/script enjeksiyonuna karşı korumalı, saf Dart Markdown görüntüleyici.
class SafeMarkdownView extends StatelessWidget {
  const SafeMarkdownView({
    super.key,
    required this.markdown,
  });

  final String markdown;

  static final RegExp _htmlTagPattern = RegExp(r'<[^>]*>');

  @override
  Widget build(BuildContext context) {
    final sanitized = _stripUnsafeHtml(markdown);
    final blocks = _parseBlocks(sanitized);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          blocks[i],
          if (i < blocks.length - 1) const SizedBox(height: AppSpacing.sm + 2),
        ],
      ],
    );
  }

  String _stripUnsafeHtml(String input) {
    return input.replaceAll(_htmlTagPattern, '');
  }

  List<Widget> _parseBlocks(String source) {
    final lines = source.split('\n');
    final widgets = <Widget>[];
    var inCodeBlock = false;
    final codeBuffer = StringBuffer();

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      if (line.trimLeft().startsWith('```')) {
        if (inCodeBlock) {
          widgets.add(_CodeBlock(code: codeBuffer.toString().trimRight()));
          codeBuffer.clear();
          inCodeBlock = false;
        } else {
          inCodeBlock = true;
        }
        continue;
      }

      if (inCodeBlock) {
        codeBuffer.writeln(rawLine);
        continue;
      }

      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;

      if (trimmed.startsWith('### ')) {
        widgets.add(_HeadingBlock(text: trimmed.substring(4), level: 3));
      } else if (trimmed.startsWith('## ')) {
        widgets.add(_HeadingBlock(text: trimmed.substring(3), level: 2));
      } else if (trimmed.startsWith('# ')) {
        widgets.add(_HeadingBlock(text: trimmed.substring(2), level: 1));
      } else if (trimmed.startsWith('- ') || trimmed.startsWith('* ')) {
        widgets.add(_BulletBlock(text: trimmed.substring(2)));
      } else {
        widgets.add(_RichParagraph(text: trimmed));
      }
    }

    if (inCodeBlock && codeBuffer.isNotEmpty) {
      widgets.add(_CodeBlock(code: codeBuffer.toString().trimRight()));
    }

    return widgets;
  }
}

class _HeadingBlock extends StatelessWidget {
  const _HeadingBlock({required this.text, required this.level});

  final String text;
  final int level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = switch (level) {
      1 => theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      2 => theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      _ => theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    };
    return Text(text, style: style);
  }
}

class _BulletBlock extends StatelessWidget {
  const _BulletBlock({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 6, right: 8),
          child: Icon(Icons.circle, size: 6, color: AppColors.primary),
        ),
        Expanded(child: _RichParagraph(text: text)),
      ],
    );
  }
}

class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: SelectableText(
        code,
        style: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          height: 1.45,
        ),
      ),
    );
  }
}

class _RichParagraph extends StatelessWidget {
  const _RichParagraph({required this.text});

  final String text;

  static final RegExp _tokenPattern = RegExp(
    r'(\*\*[^*]+\*\*|`[^`]+`|\[[^\]]+\]\([^)]+\))',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodyMedium?.copyWith(height: 1.55);
    final spans = <InlineSpan>[];

    var lastIndex = 0;
    for (final match in _tokenPattern.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, match.start)));
      }
      final token = match.group(0)!;
      if (token.startsWith('**') && token.endsWith('**')) {
        spans.add(
          TextSpan(
            text: token.substring(2, token.length - 2),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        );
      } else if (token.startsWith('`') && token.endsWith('`')) {
        spans.add(
          TextSpan(
            text: token.substring(1, token.length - 1),
            style: TextStyle(
              fontFamily: 'monospace',
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        );
      } else if (token.startsWith('[')) {
        final closeBracket = token.indexOf('](');
        final label = token.substring(1, closeBracket);
        final url = token.substring(closeBracket + 2, token.length - 1);
        final safe = isSafeExternalUrl(url);
        spans.add(
          TextSpan(
            text: safe ? label : '$label (engellenen link)',
            style: TextStyle(
              color: safe ? AppColors.primary : AppColors.error,
              decoration: safe ? TextDecoration.underline : null,
            ),
          ),
        );
      }
      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }

    return SelectableText.rich(
      TextSpan(style: baseStyle, children: spans),
    );
  }
}
