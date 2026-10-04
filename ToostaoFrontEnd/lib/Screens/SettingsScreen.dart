import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Services/PluggyServicesDART.dart';
import 'ConnectBankScreen.dart';
import 'SendCode.dart';
import 'EnterScreen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final PluggyService pluggyService = PluggyService();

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

  Future<void> _adicionarBanco() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConnectBankScreen()),
    );
    // volta e não precisa recarregar nada aqui — quem mostra a lista
    // (ProfileScreen/HomePage) já busca de novo sozinho ao reabrir.
  }

  Future<void> _abrirDesconectarBanco() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: ColorBlackGreen,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return FutureBuilder<List<dynamic>>(
              future: pluggyService.buscarBancosVinculados(),
              builder: (context, snapshot) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Desconectar banco', style: AppTextStyles.subtitle2),
                      const SizedBox(height: 16),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (!snapshot.hasData || snapshot.data!.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Nenhum banco vinculado ainda.',
                            style: AppTextStyles.text1,
                          ),
                        )
                      else
                        ...snapshot.data!.map((banco) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: GlassCard(
                              child: Row(
                                children: [
                                  Icon(Icons.account_balance, color: ColorWhite),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      banco['nome'] ?? 'Banco conectado',
                                      style: AppTextStyles.text1,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final removido = await pluggyService
                                          .desconectarBanco(banco['itemId']);

                                      if (!mounted) return;

                                      if (removido) {
                                        Navigator.pop(context);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Banco desconectado.'),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Não foi possível desconectar. Tente de novo.'),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text(
                                      'Desconectar',
                                      style: TextStyle(color: Colors.redAccent),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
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
              Icon(Icons.chevron_right, color: corSeta ?? ColorWhite.withValues(alpha: 0.5)),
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF79CFCB),
        elevation: 0,
        title: Text(
          'Configurações',
          style: AppTextStyles.subtitle2.copyWith(color: Colors.black),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _opcao(
            icone: Icons.add_circle_outline,
            titulo: 'Adicionar outro banco',
            onTap: _adicionarBanco,
          ),
          _opcao(
            icone: Icons.link_off,
            titulo: 'Desconectar banco',
            onTap: _abrirDesconectarBanco,
          ),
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
    );
  }
}
