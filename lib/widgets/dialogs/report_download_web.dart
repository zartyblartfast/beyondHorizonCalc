import 'dart:js_interop';
import 'package:web/web.dart' as web;

void downloadReport(String htmlDocument) {
  final blob = web.Blob(
      [htmlDocument.toJS].toJS, web.BlobPropertyBag(type: 'text/html'));
  final url = web.URL.createObjectURL(blob);
  web.HTMLAnchorElement()
    ..href = url
    ..download = 'long_line_of_sight_report.html'
    ..click();
  web.URL.revokeObjectURL(url);
}
