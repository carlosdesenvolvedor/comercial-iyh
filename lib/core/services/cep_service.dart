
import 'dart:convert';
import 'package:http/http.dart' as http;

class CepService {
  static Future<Map<String, dynamic>?> fetchAddress(String cep) async {
    final cleanCep = cep.replaceAll(RegExp(r'\D'), '');

    if (cleanCep.length != 8) return null;

    try {
      final response = await http.get(Uri.parse('https://viacep.com.br/ws/$cleanCep/json/'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data.containsKey('erro')) {
          return null; // CEP doesn't exist
        }
        return data;
      }
    } catch (e) {
      // Handle network errors silently or log
    }
    return null;
  }
}
