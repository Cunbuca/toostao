import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FotoPerfil {
  static final ValueNotifier<Uint8List?> notifier = ValueNotifier(null);

  // lê a foto salva do usuário logado e avisa quem estiver ouvindo
  static Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';
    final b64 = prefs.getString('fotoPerfil_$email');
    notifier.value = b64 != null ? base64Decode(b64) : null;
  }

  // salva a foto e avisa quem estiver ouvindo
  static Future<void> salvar(Uint8List bytes) async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('email') ?? '';
    await prefs.setString('fotoPerfil_$email', base64Encode(bytes));
    notifier.value = bytes;
  }

  // abre a galeria, salva a escolha e avisa quem estiver ouvindo
  // retorna true se o usuário escolheu uma foto
  static Future<bool> escolher() async {
    final picker = ImagePicker();
    final XFile? foto = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (foto == null) return false;

    final bytes = await foto.readAsBytes();
    await salvar(bytes);
    return true;
  }

  // usado no logout
  static void limpar() => notifier.value = null;
}