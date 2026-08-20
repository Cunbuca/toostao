import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Widgets/AutoCarousel.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'EnterScreen.dart';
import 'SettingsScreen.dart';

/// TELA DE PERFIL — VERSÃO B
/// Baseada no wireframe enviado: header com foto/nome/conta vinculada,
/// caixas em efeito Liquid Glass, e a caixa "Bancos vinculados / Meus
/// limites / Informe de rendimentos" como um carrossel que gira sozinho
/// (mesma lógica dinâmica da Home) mas pode ser arrastado livremente.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String usuario = '';
  String email = '';
  Uint8List? imagem;

  Future<void> logout() async {
  final prefs = await SharedPreferences.getInstance();

  await prefs.remove('token');
  await prefs.remove('usuario');
  await prefs.remove('nome');
  await prefs.remove('email');

  if (!mounted) return;

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) => const EnterScreen(),
    ),
    (route) => false,
  );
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

      if (!mounted) return;

    setState(() {
      imagem = bytes;
    });
  }

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      usuario = prefs.getString('usuario') ?? '';
      email = prefs.getString('email') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // FOTO DE PERFIL
                GestureDetector(
                onTap: escolherFoto,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ColorWhite.withOpacity(0.06),
                    border: Border.all(
                      color: ColorWhite.withOpacity(0.25),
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
                          Icons.person_outline,
                          size: 44,
                          color: ColorWhite.withOpacity(0.6),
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
                    Text(usuario.isEmpty ? 'Nome de usuário' : usuario,
                        style: AppTextStyles.subtitle2),
                    const SizedBox(width: 4),
                    Icon(Icons.chevron_right, color: ColorWhite.withOpacity(0.6)),
                  ],
                ),
              ),
              const SizedBox(height: 6),

              Row(
                children: [
                  Expanded(child: Divider(color: ColorWhite.withOpacity(0.3))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text('Conta vinculada ao banco',
                        style: GoogleFonts.poppins(
                            color: ColorWhite.withOpacity(0.6), fontSize: 12)),
                  ),
                  Expanded(child: Divider(color: ColorWhite.withOpacity(0.3))),
                ],
              ),

              const SizedBox(height: 24),

              GlassCard(
                child: Row(
                  children: [
                    Icon(Icons.verified_user_outlined, color: ColorWhite),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Verificação de duas etapas', style: AppTextStyles.text1),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // CARROSSEL: Bancos vinculados / Meus limites / Informe de rendimentos
              AutoCarousel(
                height: 74,
                children: [
                  _opcaoCarrossel(Icons.account_balance_outlined, 'Bancos\nvinculados'),
                  _opcaoCarrossel(Icons.speed_outlined, 'Meus\nlimites'),
                  _opcaoCarrossel(Icons.description_outlined, 'Informe de\nrendimentos'),
                ],
              ),

              const SizedBox(height: 16),

              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
                child: GlassCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.settings_outlined,
                        color: ColorWhite,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Configurações do app',
                          style: AppTextStyles.text1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              GlassCard(
                tintOpacity: 0.15,
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: ColorWhite.withOpacity(0.7)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Central de ajuda',
                          style: AppTextStyles.text1.copyWith(color: ColorWhite.withOpacity(0.7))),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // DESCONECTAR CONTA — estado esmaecido no wireframe
              GestureDetector(
                onTap: logout,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: ColorWhite.withOpacity(0.15),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      'Desconectar conta',
                      style: GoogleFonts.poppins(
                        color: ColorWhite.withOpacity(0.3),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),


              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _opcaoCarrossel(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: ColorWhite, size: 20),
            const SizedBox(width: 8),
            Text(label,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(color: ColorWhite, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
