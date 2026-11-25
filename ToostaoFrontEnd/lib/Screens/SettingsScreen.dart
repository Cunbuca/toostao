import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/ApiConfig.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Services/FinanceData.dart';
import '../Services/FotoPerfil.dart';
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
    await prefs.remove('user_id');
    await prefs.remove('email');

    FinanceData.invalidar(); 
    FotoPerfil.limpar();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const EnterScreen()),
      (route) => false,
    );
  }

  
  Future<void> _excluirConta() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('user_id');

    if (!mounted) return;

    if (userId == null || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão inválida. Entre novamente e tente de novo.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final senhaController = TextEditingController();
    bool carregando = false;
    bool senhaVisivel = false;
    String? erro;

    final mensagem = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> confirmar() async {
              final senha = senhaController.text;
              if (senha.isEmpty) {
                setDialogState(() => erro = 'Digite sua senha.');
                return;
              }

              setDialogState(() {
                carregando = true;
                erro = null;
              });

              try {
                final response = await http.post(
                  Uri.parse(ApiConfig.url('/Controller/requestAccountDeletion')),
                  headers: {'Content-Type': 'application/json'},
                  body: jsonEncode({'user_id': userId, 'password': senha}),
                );

                Map<String, dynamic> dados = {};
                try {
                  dados = jsonDecode(response.body) as Map<String, dynamic>;
                } catch (_) {}

                if (response.statusCode == 200) {
                  if (dialogContext.mounted) {
                    Navigator.pop(
                      dialogContext,
                      dados['message']?.toString() ??
                          'Sua conta foi agendada para exclusão.',
                    );
                  }
                } else {
                  setDialogState(() {
                    carregando = false;
                    erro = dados['message']?.toString() ??
                        'Não foi possível excluir a conta.';
                  });
                }
              } catch (_) {
                setDialogState(() {
                  carregando = false;
                  erro = 'Não foi possível conectar ao servidor.';
                });
              }
            }

            return AlertDialog(
              backgroundColor: ColorBlackGreen,
              title: Text('Excluir conta', style: AppTextStyles.subtitle2),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sua conta será agendada para exclusão. Você terá 15 dias '
                      'para recuperá-la pelo link enviado ao seu e-mail; depois '
                      'disso, ela e seus dados serão apagados definitivamente.',
                      style: AppTextStyles.text1,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Digite sua senha para confirmar:',
                      style: AppTextStyles.text1.copyWith(
                        color: ColorWhite.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: senhaController,
                      obscureText: !senhaVisivel,
                      enabled: !carregando,
                      style: GoogleFonts.poppins(),
                      decoration: InputDecoration(
                        hintText: 'Senha',
                        filled: true,
                        fillColor: ColorWhite,
                        suffixIcon: IconButton(
                          icon: Icon(
                            senhaVisivel
                                ? Icons.visibility
                                : Icons.visibility_off,
                          ),
                          onPressed: () {
                            setDialogState(() => senhaVisivel = !senhaVisivel);
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    if (erro != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        erro!,
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      carregando ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: carregando ? null : confirmar,
                  child: carregando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.redAccent,
                          ),
                        )
                      : const Text(
                          'Excluir conta',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                ),
              ],
            );
          },
        );
      },
    );

    
    if (mensagem == null) return;

    
    await prefs.remove('token');
    await prefs.remove('user_id');
    await prefs.remove('email');
    await prefs.remove('username');
    await prefs.remove('name');

    FinanceData.invalidar();
    FotoPerfil.limpar();

    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const EnterScreen()),
      (route) => false,
    );

    messenger.showSnackBar(
      SnackBar(content: Text(mensagem), duration: const Duration(seconds: 6)),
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
                    _opcao(
                      icone: Icons.delete_forever_outlined,
                      titulo: 'Excluir conta',
                      onTap: _excluirConta,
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