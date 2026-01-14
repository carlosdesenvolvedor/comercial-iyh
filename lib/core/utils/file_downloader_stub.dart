import 'dart:io';
import 'package:file_picker/file_picker.dart';

Future<void> downloadCsvInternal(String content, String fileName) async {
  try {
    String? outputFile = await FilePicker.platform.saveFile(
      dialogTitle: 'Salvar CSV',
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (outputFile != null) {
      // Ensure extension (.csv) is present if user didn't type it (Windows sometimes needs this)
      if (!outputFile.toLowerCase().endsWith('.csv')) {
        outputFile = '$outputFile.csv';
      }
      
      final file = File(outputFile);
      await file.writeAsString(content);
    }
  } catch (e) {
    print('Error saving file: $e');
  }
}
