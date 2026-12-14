import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/view/base/custom_app_bar.dart';

class HtmlViewScreen extends StatelessWidget {
  final String? title;
  final String? url;
  const HtmlViewScreen({Key? key, required this.url, required this.title})
      : super(key: key);

  /// Removes empty paragraphs / extra breaks that create large white gaps.
  String _cleanHtml(String? html) {
    if (html == null || html.trim().isEmpty) return '';
    var cleaned = html
        .replaceAll(RegExp(r'&nbsp;|&#160;', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\u00a0'), ' ');

    // Strip empty / whitespace-only blocks (often cause huge gaps after <hr>).
    final emptyBlock = RegExp(
      r'<(p|div|span|h[1-6]|li|section|article)[^>]*>'
      r'(\s|<br\s*/?>|'
      r'<(?:span|strong|em|b|i|font)[^>]*>\s*</(?:span|strong|em|b|i|font)>)*'
      r'</\1>',
      caseSensitive: false,
    );
    String previous;
    do {
      previous = cleaned;
      cleaned = cleaned.replaceAll(emptyBlock, '');
    } while (cleaned != previous);

    return cleaned
        .replaceAll(
          RegExp(r'(<br\s*/?>\s*){2,}', caseSensitive: false),
          '<br>',
        )
        .replaceAll(RegExp(r'(<hr\s*/?>\s*){2,}', caseSensitive: false), '<hr>')
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomAppBar(title: title),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeSmall,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeLarge,
              ),
              child: Html(
                data: _cleanHtml(url),
                style: {
                  'body': Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                    fontSize: FontSize(14),
                    lineHeight: const LineHeight(1.45),
                    color: const Color(0xFF1A1A1A),
                  ),
                  'p': Style(
                    margin: Margins.only(bottom: 8),
                    padding: HtmlPaddings.zero,
                  ),
                  'div': Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  'h1': Style(
                    margin: Margins.only(top: 12, bottom: 8),
                    fontSize: FontSize(18),
                    fontWeight: FontWeight.w700,
                  ),
                  'h2': Style(
                    margin: Margins.only(top: 12, bottom: 8),
                    fontSize: FontSize(16),
                    fontWeight: FontWeight.w700,
                  ),
                  'h3': Style(
                    margin: Margins.only(top: 10, bottom: 6),
                    fontSize: FontSize(15),
                    fontWeight: FontWeight.w700,
                  ),
                  'h4': Style(
                    margin: Margins.only(top: 10, bottom: 6),
                    fontSize: FontSize(14),
                    fontWeight: FontWeight.w700,
                  ),
                  'ul': Style(
                    margin: Margins.only(bottom: 8),
                    padding: HtmlPaddings.only(left: 18),
                  ),
                  'ol': Style(
                    margin: Margins.only(bottom: 8),
                    padding: HtmlPaddings.only(left: 18),
                  ),
                  'li': Style(
                    margin: Margins.only(bottom: 4),
                  ),
                  'hr': Style(
                    margin: Margins.symmetric(vertical: 8),
                    height: Height(1),
                  ),
                  'br': Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
