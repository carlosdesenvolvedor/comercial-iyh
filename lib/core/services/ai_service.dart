import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart'; // Add this if needed or rely on http auto
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:sistema_iyh/core/services/secrets.dart';

final aiServiceProvider = Provider((ref) => AiService());

class AiService {
  // Production URL from Render
  final String baseUrl;
  // Note: For security, this should ideally be handled via a proxy backend,
  // but as per integration instructions, we are adding the header here.
  final String apiKey;

  AiService({
    this.baseUrl = 'https://integration-ai-power.onrender.com',
    this.apiKey = Secrets.aiApiKey, // Token moved to secrets.dart
  });

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'X-API-KEY': apiKey,
        'Accept': 'application/json',
      };

  Future<double?> getPriceSuggestion(String productName) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/chat-free'),
            headers: _headers,
            body: jsonEncode({
              'message':
                  'Atue como um especialista em precificação. Sugira apenas um número (double) para o preço de venda do produto: "$productName". Responda apenas o número bruto, sem texto, exemplo: 150.00',
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        String content = '';

        // The new API uses "reply" according to the guide
        if (data is Map) {
          content = data['reply'] ??
              data['response'] ??
              data['message'] ??
              response.body;
        } else {
          content = response.body;
        }

        final cleanPrice = content.replaceAll(RegExp(r'[^0-9.]'), '');
        return double.tryParse(cleanPrice);
      }
    } catch (e) {
      print('AI Service Error: $e');
    }
    return null;
  }

  Future<String> askAssistant(String question,
      {Map<String, dynamic>? contextData}) async {
    try {
      String fullMessage = question;
      if (contextData != null && contextData.isNotEmpty) {
        final jsonContext = jsonEncode(contextData);
        fullMessage = "--- DADOS DO SISTEMA FIREBASE (SOURCE OF TRUTH) ---\n"
            "$jsonContext\n"
            "--- FIM DOS DADOS ---\n\n"
            "Instrução: Use os dados acima para responder. Importante: ITENS COM QTD (Quantidade) ZERO são produtos registrados no sistema que estão ESGOTADOS. Se o usuário perguntar sobre estoque ou produtos, você DEVE listar também os itens esgotados como candidatos a reposição.\n"
            "Pergunta do usuário: $question";
      }

      final response = await http
          .post(
            Uri.parse('$baseUrl/ai/chat-free'),
            headers: _headers,
            body: jsonEncode({
              'message': fullMessage,
            }),
          )
          .timeout(const Duration(seconds: 40));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data is Map) {
          if (data.containsKey('reply')) return data['reply'];
          if (data.containsKey('response')) return data['response'];
          if (data.containsKey('answer')) return data['answer'];
          if (data.containsKey('message')) return data['message'];
        }
        return response.body;
      } else {
        return 'Erro na API (${response.statusCode}): ${response.body}';
      }
    } catch (e) {
      return 'Erro de conexão: $e';
    }
  }

  /// Extracts JSON from a string that might contain Markdown blocks or extra text
  String tryExtractJson(String text) {
    try {
      jsonDecode(text);
      return text; // Already valid JSON
    } catch (_) {
      // Try to find ```json ... ```
      if (text.contains('```json')) {
        final part = text.split('```json')[1].split('```')[0].trim();
        return part;
      }
      // Try to find [ ... ] or { ... }
      final startIndex = text.indexOf(RegExp(r'[\{\[]'));
      final endIndex = text.lastIndexOf(RegExp(r'[\}\]]'));
      if (startIndex != -1 && endIndex != -1 && endIndex > startIndex) {
        return text.substring(startIndex, endIndex + 1);
      }
      return text;
    }
  }

  // Robust PDF Upload with fallback endpoints
  Future<String> uploadAndAnalyzePdf(Uint8List fileBytes, String filename,
      {String? query, bool vision = false}) async {
    // The error in screenshot showed analyze_pdf (underscore)
    // The user mentioned analyze-pdf (hyphen)
    // We will try analyze-pdf first, then fallback to analyze_pdf if it fails
    final endpoints = [
      '/ai/analyze-pdf',
      '/ai/analyze_pdf',
    ];

    final finalQuery = query ??
        (vision
            ? "Extrair lista de produtos deste PDF visualmente. Retorne um JSON com a chave 'products' contendo: nome, codigo, preco, unidade, imageBase64 (crop da imagem do produto se disponível)."
            : "Extrair lista de produtos deste PDF da Hayamax. Retorne um JSON array com os campos: code, description, brand, cost_price, stock. Ignore cabeçalhos e rodapés.");

    String lastError = '';

    for (var endpoint in endpoints) {
      try {
        final url = Uri.parse('$baseUrl$endpoint');
        print('AI Service: Tentando PDF em $url (Vision: $vision)');

        var request = http.MultipartRequest('POST', url);

        // Browsers are case-sensitive for preflight headers. Lowercase 'x-api-key' is more common.
        request.headers.addAll({
          'x-api-key': apiKey,
          'Accept': 'application/json',
        });

        request.files.add(
          http.MultipartFile.fromBytes(
            'pdf',
            fileBytes,
            filename: filename,
            contentType: MediaType('application', 'pdf'),
          ),
        );

        request.fields['question'] = finalQuery;
        if (vision) request.fields['vision'] = 'true';

        var streamedResponse = await request.send();
        var response = await http.Response.fromStream(streamedResponse);

        print('AI Service Status ($endpoint): ${response.statusCode}');

        if (response.statusCode == 200) {
          return response.body;
        } else {
          String errorMessage = response.body;
          try {
            final errorData = jsonDecode(response.body);
            if (errorData is Map && errorData.containsKey('error')) {
              errorMessage = errorData['error'].toString();
            }
          } catch (_) {}
          lastError = 'Servidor (${response.statusCode}): $errorMessage';
          continue;
        }
      } catch (e) {
        print('AI Service Exception ($endpoint): $e');
        lastError = 'Conexão falhou ($endpoint): $e';
      }
    }

    return 'Erro ao processar PDF: $lastError';
  }

  Future<String> scrapeHayamax(String targetUrl) async {
    final endpoints = [
      '/ai/scrape_hayamax',
      '/ai/scrape-hayamax',
    ];

    String lastError = '';

    for (var endpoint in endpoints) {
      try {
        final url = Uri.parse('$baseUrl$endpoint');
        print('AI Service: Tentando Scraper em $url');

        final response = await http.post(
          url,
          headers: {
            'x-api-key': apiKey,
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'url': targetUrl}),
        );

        print('Scraper Status ($endpoint): ${response.statusCode}');
        if (response.statusCode == 200) {
          return response.body;
        } else {
          String errorMessage = response.body;
          try {
            final errorData = jsonDecode(response.body);
            if (errorData is Map && errorData.containsKey('error')) {
              errorMessage = errorData['error'].toString();
            }
          } catch (_) {}
          lastError = '($endpoint): $errorMessage';
          continue;
        }
      } catch (e) {
        lastError = 'Erro de conexão ($endpoint): $e';
        continue;
      }
    }
    throw Exception('Erro no Scraper: $lastError');
  }

  Future<String> parseHayamaxHtml(String htmlContent) async {
    final endpoints = [
      '/ai/parse_hayamax_html',
      '/ai/parse-hayamax-html',
      '/ai/parse_hayamax',
      '/ai/parse-hayamax',
    ];

    String lastError = '';

    for (var endpoint in endpoints) {
      try {
        final url = Uri.parse('$baseUrl$endpoint');
        print('AI Service: Tentando Parser em $url');

        final response = await http.post(
          url,
          headers: {
            'x-api-key': apiKey,
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: jsonEncode({'html': htmlContent}),
        );

        print('Parser Status ($endpoint): ${response.statusCode}');

        if (response.statusCode == 200) {
          return response.body;
        } else {
          String errorMessage = response.body;
          try {
            final errorData = jsonDecode(response.body);
            if (errorData is Map && errorData.containsKey('error')) {
              errorMessage = errorData['error'].toString();
            }
          } catch (_) {}
          lastError = '($endpoint): $errorMessage';
          continue;
        }
      } catch (e) {
        lastError = 'Erro de conexão ($endpoint): $e';
        continue;
      }
    }

    throw Exception('Erro ao processar HTML: $lastError');
  }
}
