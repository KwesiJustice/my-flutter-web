// web_download_helper.dart
// Only imported on web
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

void downloadImageWeb(List<int> imageBytes, String fileName) {
  final blob = html.Blob([imageBytes]);
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..click();
  html.Url.revokeObjectUrl(url);
}
