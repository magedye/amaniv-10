import 'control_file_service.dart';

ControlFileService createControlFileService() => _StubControlFileService();

class _StubControlFileService implements ControlFileService {
  @override
  Future<void> downloadText({
    required String filename,
    required String content,
  }) async {
    throw UnsupportedError('تصدير الملفات متاح في نسخة الويب حالياً');
  }

  @override
  Future<String?> pickTextFile() async {
    throw UnsupportedError('استيراد الملفات متاح في نسخة الويب حالياً');
  }
}
