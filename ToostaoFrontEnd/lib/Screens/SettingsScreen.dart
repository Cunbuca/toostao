import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import 'SendCode.dart';
import 'EnterScreen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _trocarSenha() async {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
    );
  }

  Future<void> _sairDaConta() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('usuario');
    await prefs.remove('nome');
    await prefs.remove('email');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const EnterScreen()),
      (route) => false,
    );
  }

  Future<void> _abrirSobreOApp() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: ColorBlackGreen,
          title: Text('Sobre o app', style: AppTextStyles.subtitle2),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Toostão', style: AppTextStyles.text1),
              const SizedBox(height: 4),
              Text('Versão 1.0.0', style: AppTextStyles.text1),
              const SizedBox(height: 12),
              Text(
                'Trabalho de Conclusão de Curso.',
                style: AppTextStyles.text1.copyWith(
                  color: ColorWhite.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }

  Widget _opcao({
    required IconData icone,
    required String titulo,
    required VoidCallback onTap,
    Color? corIcone,
    Color? corTexto,
    Color? corSeta,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          child: Row(
            children: [
              Icon(icone, color: corIcone ?? ColorWhite),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  titulo,
                  style: GoogleFonts.poppins(
                    color: corTexto ?? ColorWhite,
                    fontSize: 14,
                  ),
                ),
              ),
              Icon(Icons.chevron_right,
                  color: corSeta ?? ColorWhite.withValues(alpha: 0.5)),
            ],
          ),
        ),
      ),
    );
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

              // CABEÇALHO: botão voltar + título (sem barra colorida)
              Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: ColorWhite),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Configurações',
                    style: AppTextStyles.subtitle2,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    _opcao(
                      icone: Icons.lock_outline,
                      titulo: 'Trocar senha',
                      onTap: _trocarSenha,
                    ),
                    _opcao(
                      icone: Icons.info_outline,
                      titulo: 'Sobre o app',
                      onTap: _abrirSobreOApp,
                    ),
                    const SizedBox(height: 20),
                    _opcao(
                      icone: Icons.logout,
                      titulo: 'Sair da conta',
                      onTap: _sairDaConta,
                      corSeta: Colors.redAccent,
                      corIcone: Colors.redAccent,
                      corTexto: Colors.redAccent,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}