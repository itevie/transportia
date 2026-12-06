import 'package:html/parser.dart' as html;

String stripHtml(String value) {
  return html.parse(value).body?.text ?? '';
}

String? oneOf(List<String?> values) {
  return values.firstWhere(
    (x) => x != null && x.isNotEmpty,
    orElse: () => null,
  );
}
