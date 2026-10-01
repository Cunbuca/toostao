import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';


class ApiClient {
  static const String _baseUrl = 'https://toostao-production.up.railway.app';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> _salvarToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<Map<String, dynamic>> _post(
    String rota, {
    Map<String, dynamic>? body,
    bool comToken = false,
  }) async {
    final url = Uri.parse('$_baseUrl/Controller/$rota');

    final headers = <String, String>{
      'content-type': 'application/json',
    };

    if (comToken) {
      final token = await _getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    try {
      final response = await http
          .post(
            url,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(const Duration(seconds: 15));

      final dados = jsonDecode(response.body) as Map<String, dynamic>;

      // Se veio um NewToken na resposta, já salva automaticamente
      if (dados['NewToken'] != null) {
        await _salvarToken(dados['NewToken']);
      }

      return dados;
    } catch (e) {
      return {
        'status': false,
        'mensagem': 'Erro de conexão: $e',
      };
    }
  }

  Future<Map<String, dynamic>> cadastro({
    required String nome,
    required String usuario,
    required String email,
    required String senha,
  }) {
    return _post('cadastro', body: {
      'nome': nome,
      'usuario': usuario,
      'Email': email,
      'senha': senha,
    });
  }

  Future<Map<String, dynamic>> loginComSenha({
    required String email,
    required String senha,
  }) {
    return _post('login', body: {
      'Email': email,
      'Senha': senha,
    });
  }


  Future<Map<String, dynamic>> loginComToken() {
    return _post('login', comToken: true);
  }


  Future<Map<String, dynamic>> esqueciSenha({required String email}) {
    return _post('esqueciSenha', body: {
      'Email': email,
    });
  }


  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('usuario');
    await prefs.remove('nome');
    await prefs.remove('email');
  }
}