
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final imageUploadServiceProvider = Provider((ref) => ImageUploadService());

class ImageUploadService {
  final String cloudName = 'dhje7haru';
  final String uploadPreset = 'iyh_preset';

  Future<String?> uploadImage(Uint8List fileBytes) async {
    try {
      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      print('Cloudinary: Fazendo upload de ${fileBytes.length} bytes...');
      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          fileBytes,
          filename: 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg',
        ));

      final response = await request.send();
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(responseString);
        return jsonResponse['secure_url'] as String;
      } else {
        print('Cloudinary Upload Error: $responseString');
        return null;
      }
    } catch (e) {
      print('Image Upload Exception: $e');
      return null;
    }
  }
}
