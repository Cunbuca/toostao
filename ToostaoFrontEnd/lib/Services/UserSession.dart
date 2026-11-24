import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/ApiConfig.dart';

class UserSession {
  /// Nome de usuário guardado; se ainda não existir, busca no servidor.
  static Future<String> nomeDeUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final salvo = prefs.getString('username');
    if (salvo != null && salvo.isNotEmpty) return salvo;

    await atualizarPeloServidor();
    return prefs.getString('username') ?? '';
  }

  /// Renova os dados do usuário usando o token atual (rota de login com Bearer).
  static Future<void> atualizarPeloServidor() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      if (token == null || token.isEmpty) return;

      final r = await http.post(
        Uri.parse(ApiConfig.url('/Controller/login')),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (r.statusCode != 200) return;

      final d = jsonDecode(r.body);
      if (d['username'] != null) {
        await prefs.setString('username', d['username'].toString());
      }
      if (d['name'] != null) {
        await prefs.setString('name', d['name'].toString());
      }
    } catch (_) {}
  }
}