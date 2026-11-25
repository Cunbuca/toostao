import 'dart:convert';
import '../Constants/ApiConfig.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'FinanceData.dart';

class LimiteBancosException implements Exception {
  final String mensagem;

  const LimiteBancosException(this.mensagem);

  @override
  String toString() => mensagem;
}

class PluggyService {
  static const int limiteBancos = 5;

  final String apiBase = ApiConfig.base;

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

  bool _atingiuLimite(http.Response response) {
    if (response.statusCode != 403) return false;
    try {
      final data = jsonDecode(response.body);
      return data is Map && data["code"] == "bank_limit";
    } catch (_) {
      return false;
    }
  }

  Future<String?> buscarConnectToken() async {
    try {
      final token = await _getToken();
      final headers = await _headers();

      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/connectToken"),
        headers: headers,
        body: jsonEncode({"Token": token}),
      );

      if (_atingiuLimite(response)) {
        throw const LimiteBancosException(
          'Você já conectou o máximo de $limiteBancos bancos. '
          'Desconecte um para adicionar outro.',
        );
      }

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      return data["connectToken"];
    } on LimiteBancosException {
      rethrow;
    } catch (e) {
      return null;
    }
  }

  Future<bool> salvarItem(dynamic item) async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/saveItem"),
        headers: await _headers(),
        body: jsonEncode(item),
      );

      if (_atingiuLimite(response)) {
        throw const LimiteBancosException(
          'Você já conectou o máximo de $limiteBancos bancos. '
          'Desconecte um para adicionar outro.',
        );
      }

      if (response.statusCode != 200) {
        final limpo = response.body
            .replaceAll(RegExp(r'<style[\s\S]*?</style>'), '')
            .replaceAll(RegExp(r'<[^>]*>'), ' ')
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();
        debugPrint('saveItem erro ${response.statusCode}: $limpo');
        return false;
      }

      FinanceData.invalidar();
      return true;
    } on LimiteBancosException {
      rethrow;
    } catch (e) {
      debugPrint('saveItem exceção: $e');
      return false;
    }
  }

  Future<bool> desconectarBanco(String itemId) async {
    try {
      final headers = await _headers();
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/disconnectBank"),
        headers: headers,
        body: jsonEncode({"itemId": itemId}),
      );

      if (response.statusCode != 200) {
        print(response.body);
        return false;
      }

      final data = jsonDecode(response.body);
      final removido = data["status"] == true && data["removed"] == true;
      if (removido) FinanceData.invalidar();
      return removido;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<List<dynamic>> buscarBancosVinculados() async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/getConnectedBanks"),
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

      if (data["banks"] == null) {
        return [];
      }

      return data["banks"];
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<dynamic>> buscarContas() async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/accounts"),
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

      if (data["accounts"] == null) {
        return [];
      }

      return data["accounts"];
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<dynamic>> buscarTransacoes(String accountId) async {
    try {
      final response = await http.post(
        Uri.parse("$apiBase/index.php/Pluggy/transactions/$accountId"),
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

      if (data["transactions"] == null) {
        return [];
      }

      return data["transactions"];
    } catch (e) {
      print(e);
      return [];
    }
  }
}