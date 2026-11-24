import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'EnterScreen.dart';
import 'SettingsScreen.dart';
import '../Services/FotoPerfil.dart';
import '../Services/UserSession.dart';
import '../Services/FinanceData.dart';

/// TELA DE PERFIL
/// Fundo branco, header com foto/nome/conta vinculada, botão de
/// Configurações no topo e Central de ajuda fixa na base da tela.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String usuario = '';
  String email = '';
  Uint8List? imagem;

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  // ---------- Dados do usuário + foto ----------
  Future<void> carregarDados() async {
  final prefs = await SharedPreferences.getInstance();

  final emailSalvo = prefs.getString('email') ?? '';
  final fotoB64 = prefs.getString('fotoPerfil_$emailSalvo');
  final nome = await UserSession.nomeDeUsuario();

  if (!mounted) return;

  setState(() {
    usuario = nome;
    email = emailSalvo;
    imagem = fotoB64 != null ? base64Decode(fotoB64) : null;
  });
}

  Future<void> escolherFoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? foto = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );

    if (foto == null) return;

    final bytes = await foto.readAsBytes();

    await FotoPerfil.salvar(bytes);

    if (!mounted) return;

    setState(() {
      imagem = bytes;
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('username');
    await prefs.remove('name');
    await prefs.remove('user_id');
    await prefs.remove('email');

    FinanceData.invalidar(); // evita mostrar os dados do usuário anterior

    if (!mounted) return;

    FotoPerfil.limpar();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const EnterScreen(),
      ),
      (route) => false,
    );
  }

  // ---------- Botão verde com texto preto ----------
  Widget _botaoVerde({
    required IconData icone,
    required String texto,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorGreblu,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icone, color: Colors.black),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                texto,
                style: AppTextStyles.text1.copyWith(color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Build ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // CABEÇALHO: botão voltar (preto) + título
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Perfil',
                    style: AppTextStyles.subtitle2,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // FOTO DE PERFIL
              GestureDetector(
                onTap: escolherFoto,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorGreblu.withValues(alpha: 0.12),
                    border: Border.all(
                      color: ColorGreblu.withValues(alpha: 0.5),
                      width: 1.2,
                    ),
                    image: imagem != null
                        ? DecorationImage(
                            image: MemoryImage(imagem!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: imagem == null
                      ? Icon(
                          Icons.add_a_photo_outlined,
                          size: 44,
                          color: ColorGreblu.withValues(alpha: 0.8),
                        )
                      : null,
                ),
              ),

              const SizedBox(height: 14),

              // NOME (toque leva pra edição) + conta vinculada
              GestureDetector(
                onTap: () {}, // TODO: abrir edição de perfil
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(width: 28), // equilibra a seta (4 + 24) do lado direito
                    Flexible(
                      child: Text(
                        usuario.isEmpty ? 'Nome de usuário' : usuario,
                        style: AppTextStyles.subtitle2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right,
                        color: ColorGreblu.withValues(alpha: 0.7)),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(
                    child: Divider(color: ColorGreblu.withValues(alpha: 0.3)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Conta vinculada ao banco',
                      style: GoogleFonts.poppins(
                        color: ColorGreblu.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Divider(color: ColorGreblu.withValues(alpha: 0.3)),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // CONFIGURAÇÕES DO APP
              _botaoVerde(
                icone: Icons.settings_outlined,
                texto: 'Configurações do app',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),

              // empurra o botão de ajuda para a base da tela
              const Spacer(),

              // CENTRAL DE AJUDA (fixa na base)
              _botaoVerde(
                icone: Icons.help_outline,
                texto: 'Central de ajuda',
                onTap: null, // TODO: abrir central de ajuda
              ),

              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}