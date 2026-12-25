import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// A scrollable Markdown view in the app's theme. Web links open in the
/// browser.
///
/// flutter_markdown_plus is built on the legacy Material library, so by
/// default it uses that library's light theme instead of the app's. Use this
/// widget instead of [Markdown] to get readable text in every theme.
class AppMarkdown extends StatelessWidget {
  final String data;
  const AppMarkdown({super.key, required this.data});

  /// Everything the package would otherwise colour from the legacy theme.
  static MarkdownStyleSheet styleSheet(ThemeData theme) {
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    final body = text.bodyMedium;
    final boxed = BoxDecoration(
      color: colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(2),
    );
    return MarkdownStyleSheet(
      p: body,
      // colour only, so links inside headings keep the heading's size
      a: TextStyle(color: colors.primary, decoration: TextDecoration.underline),
      h1: text.headlineSmall,
      h2: text.titleLarge,
      h3: text.titleMedium,
      h4: text.titleSmall,
      h5: text.bodyLarge,
      h6: text.bodyLarge,
      code: body?.copyWith(
        fontFamily: 'monospace',
        backgroundColor: colors.surfaceContainerHighest,
      ),
      blockquote: body,
      img: body,
      checkbox: body?.copyWith(color: colors.primary),
      listBullet: body,
      tableHead: body?.copyWith(fontWeight: FontWeight.w700),
      tableBody: body,
      tableBorder: TableBorder.all(color: theme.dividerColor),
      blockquoteDecoration: boxed,
      codeblockDecoration: boxed,
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Markdown(
      data: data,
      styleSheet: styleSheet(Theme.of(context)),
      onTapLink: (text, href, title) {
        final uri = href == null ? null : Uri.tryParse(href);
        if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
          launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      },
    );
  }
}
