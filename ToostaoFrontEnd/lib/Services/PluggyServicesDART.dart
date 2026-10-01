import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PluggyService {
  final String apiBase = kIsWeb
      ? 'http://localhost/toostao/ApiToostao'
      : 'http://10.0.2.2/toostao/ApiToostao';

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("token");
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  /*
  |--------------------------------------------------------------------------
  | CONNECT TOKEN
  |--------------------------------------------------------------------------
  */

  Future<String?> buscarConnectToken() async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/connectToken"),
        headers: await _headers(),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return null;
      }

      final data = jsonDecode(response.body);

      return data["connectToken"];
    } catch (e) {
      print(e);
      return null;
    }
  }

  /*
  |--------------------------------------------------------------------------
  | SALVAR ITEM
  |--------------------------------------------------------------------------
  */

  Future<bool> salvarItem(dynamic item) async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/saveItem") ,
        headers: await _headers(),
        body: jsonEncode(item),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return false;
      }

      return true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  /*
  |--------------------------------------------------------------------------
  | DESCONECTAR BANCO
  |--------------------------------------------------------------------------
  */

  Future<bool> desconectarBanco(String itemId) async {
    try {
      final headers = await _headers();
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/desconectarBanco"),
        headers: headers,
        body: jsonEncode({"itemId": itemId}),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return false;
      }

      final data = jsonDecode(response.body);
      return data["status"] == true && data["removido"] == true;
    } catch (e) {
      print(e);
      return false;
    }
  }

  /*
  |--------------------------------------------------------------------------
  | BUSCAR BANCOS VINCULADOS
  |--------------------------------------------------------------------------
  */

  Future<List<dynamic>> buscarBancosVinculados() async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/bancosVinculados"),
        headers: await _headers(),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return [];
      }

      final data = jsonDecode(response.body);

      if (data["status"] != true) {
        return [];
      }

      if (data["bancos"] == null) {
        return [];
      }

      return data["bancos"];
    } catch (e) {
      print(e);
      return [];
    }
  }

  /*
  |--------------------------------------------------------------------------
  | BUSCAR CONTAS
  |--------------------------------------------------------------------------
  */

  Future<List<dynamic>> buscarContas() async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/contas") ,
        headers: await _headers(),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return [];
      }

      final data = jsonDecode(response.body);

      if (data["status"] != true) {
        return [];
      }

      if (data["contas"] == null) {
        return [];
      }

      return data["contas"];
    } catch (e) {
      print(e);
      return [];
    }
  }

  /*
  |--------------------------------------------------------------------------
  | BUSCAR TRANSAÇÕES
  |--------------------------------------------------------------------------
  */

  Future<List<dynamic>> buscarTransacoes(String accountId) async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/transacoes/$accountId"),
        headers: await _headers(),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return [];
      }

      final data = jsonDecode(response.body);

      if (data["status"] != true) {
        return [];
      }

      if (data["transacoes"] == null) {
        return [];
      }

      return data["transacoes"];
    } catch (e) {
      print(e);
      return [];
    }
  }
}
