import 'file_downloader_stub.dart'
    if (dart.library.html) 'file_downloader_web.dart';

class FileDownloader {
  static Future<void> downloadCsv(String content, String fileName) async {
    await downloadCsvInternal(content, fileName);
  }
}
