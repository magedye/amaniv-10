// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:html' as html;

import 'control_file_service.dart';

ControlFileService createControlFileService() => _WebControlFileService();

class _WebControlFileService implements ControlFileService {
  @override
  Future<void> downloadText({
    required String filename,
    required String content,
  }) async {
    final blob = html.Blob([content], 'application/json;charset=utf-8');
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..download = filename
      ..style.display = 'none';
    html.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    html.Url.revokeObjectUrl(url);
  }

  @override
  Future<String?> pickTextFile() async {
    final input = html.FileUploadInputElement()
      ..accept = '.json,application/json'
      ..multiple = false;
    input.click();
    await input.onChange.first;
    final file = input.files?.isNotEmpty == true ? input.files!.first : null;
    if (file == null) return null;

    final reader = html.FileReader();
    reader.readAsText(file);
    await reader.onLoad.first;
    return reader.result?.toString();
  }
}
