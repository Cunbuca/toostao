import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../Constants/ApiConfig.dart';

class AIServiceException implements Exception {
  final String message;

  const AIServiceException(this.message);

  @override
  String toString() => message;
}

class AIService {
  Future<String> analisarGastos() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) {
      throw const AIServiceException('Faça login novamente para continuar.');
    }

    late final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/AI/analyzeExpenses'),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 55));
    } on TimeoutException {
      throw const AIServiceException(
        'A análise demorou mais que o esperado. Tente novamente.',
      );
    } on http.ClientException {
      throw const AIServiceException(
        'Não foi possível conectar à API. Verifique sua conexão e tente novamente.',
      );
    }

    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('Resposta inválida');
      }
      data = Map<String, dynamic>.from(decoded);
    } on FormatException {
      throw const AIServiceException('A API retornou uma resposta inválida.');
    }

    if (response.statusCode != 200) {
      final message = data['message'];
      throw AIServiceException(
        message is String && message.isNotEmpty
            ? message
            : 'Não foi possível gerar a análise.',
      );
    }

    final analysis = data['analysis'];
    if (analysis is! String || analysis.trim().isEmpty) {
      throw const AIServiceException('A API não retornou uma análise.');
    }
    return analysis.trim();
  }
}
