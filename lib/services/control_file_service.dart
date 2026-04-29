import 'control_file_service_stub.dart'
    if (dart.library.html) 'control_file_service_web.dart';

abstract class ControlFileService {
  static ControlFileService create() => createControlFileService();

  Future<void> downloadText({
    required String filename,
    required String content,
  });

  Future<String?> pickTextFile();
}
