import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/ApiConfig.dart';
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

  Future<void> _editarNome() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (!mounted) return;

    if (token == null || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sessão inválida. Entre novamente e tente de novo.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final controller = TextEditingController(text: usuario);
    bool carregando = false;
    String? erro;

    final novoNome = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> salvar() async {
              final nome = controller.text.trim();

              if (nome.length < 2 || nome.length > 20) {
                setDialogState(
                  () => erro = 'O nome deve ter entre 2 e 20 caracteres.',
                );
                return;
              }

              if (nome == usuario) {
                Navigator.pop(dialogContext);
                return;
              }

              setDialogState(() {
                carregando = true;
                erro = null;
              });

              try {
                final response = await http.post(
                  Uri.parse(ApiConfig.url('/Controller/updateUsername')),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $token',
                  },
                  body: jsonEncode({'username': nome}),
                );

                Map<String, dynamic> dados = {};
                try {
                  dados = jsonDecode(response.body) as Map<String, dynamic>;
                } catch (_) {}

                if (response.statusCode == 200) {
                  if (dialogContext.mounted) {
                    Navigator.pop(
                      dialogContext,
                      (dados['username'] ?? nome).toString(),
                    );
                  }
                } else {
                  setDialogState(() {
                    carregando = false;
                    erro = dados['message']?.toString() ??
                        'Não foi possível alterar o nome.';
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
              title: Text('Alterar nome de usuário',
                  style: AppTextStyles.subtitle2),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: controller,
                    enabled: !carregando,
                    autofocus: true,
                    maxLength: 20,
                    style: GoogleFonts.poppins(),
                    decoration: InputDecoration(
                      hintText: 'Novo nome de usuário',
                      filled: true,
                      fillColor: ColorGreblu.withValues(alpha: 0.12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (erro != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      erro!,
                      style: GoogleFonts.poppins(
                        color: Colors.red,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      carregando ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: carregando ? null : salvar,
                  child: carregando
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (novoNome == null) return;

    await prefs.setString('username', novoNome);
    await prefs.setString('name', novoNome);

    if (!mounted) return;

    setState(() => usuario = novoNome);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nome de usuário atualizado.')),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('user_id');
    await prefs.remove('email');

    FinanceData.invalidar();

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
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _editarNome,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(width: 28),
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
              const Spacer(),
              _botaoVerde(
                icone: Icons.help_outline,
                texto: 'Central de ajuda',
                onTap: null,
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }
}