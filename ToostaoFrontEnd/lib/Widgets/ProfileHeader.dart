import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';

class ProfileHeader extends StatefulWidget {
  final String usuario;
  final String email;

  const ProfileHeader({
    super.key,
    required this.usuario,
    required this.email,
  });

  @override
  State<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends State<ProfileHeader> {
  Uint8List? imagem;

  @override
  void initState() {
    super.initState();
    carregarFoto();
  }

  Future<void> carregarFoto() async {
    final prefs = await SharedPreferences.getInstance();

    final fotoSalva = prefs.getString('fotoPerfil');

    if (fotoSalva != null) {
      setState(() {
        imagem = base64Decode(fotoSalva);
      });
    }
  }

  Future<void> escolherFoto() async {
    final ImagePicker picker = ImagePicker();

    final XFile? foto = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (foto == null) return;

    final bytes = await foto.readAsBytes();

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'fotoPerfil',
      base64Encode(bytes),
    );

    setState(() {
      imagem = bytes;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [

        GestureDetector(
          onTap: escolherFoto,
          child: CircleAvatar(
            radius: 50,
            backgroundImage:
                imagem != null ? MemoryImage(imagem!) : null,
            child: imagem == null
                ? const Icon(
                    Icons.person,
                    size: 50,
                  )
                : null,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          widget.usuario,
          style: AppTextStyles.title1,
        ),

        Text(
          widget.email,
          style: AppTextStyles.text1,
        ),
      ],
    );
  }
}