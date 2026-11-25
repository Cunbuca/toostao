import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/ApiConfig.dart';
import 'dart:convert';
import 'LoginScreen.dart';
import 'package:http/http.dart' as http;

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> sendToBackend() async {
    if (isLoading) return;

    if (emailController.text.trim().isEmpty) {
      mostrarMensagem('Digite um e-mail.');
      return;
    }

    setState(() => isLoading = true);

    try {
      final response = await http.post(
        Uri.parse(ApiConfig.url('/Controller/requestPasswordReset')),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': emailController.text.trim()}),
      );

      Map<String, dynamic> dados;
      try {
        dados = jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        mostrarMensagem('A API retornou uma resposta inválida.');
        return;
      }

      if (response.statusCode == 200) {
        mostrarMensagem(
          dados['message']?.toString() ??
              'Se o e-mail estiver cadastrado e confirmado, você receberá um link para redefinir a senha.',
          erro: false,
        );
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      } else {
        mostrarMensagem(
          dados['message']?.toString() ??
              'Não foi possível solicitar a redefinição.',
        );
      }
    } catch (_) {
      mostrarMensagem('Não foi possível conectar ao servidor.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void mostrarMensagem(String mensagem, {bool erro = true}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.red : Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final larguraCampo = MediaQuery.of(context).size.width * 0.7;

    return Scaffold(
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: Stack(
          children: [
            
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      'assets/img/logo-branca.png',
                      fit: BoxFit.contain,
                      height: 190,
                      width: 300,
                    ),

                    
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: ColorWhite, thickness: 0.7),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'Redefina a sua senha.',
                            style: GoogleFonts.poppins(color: ColorWhite),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Divider(color: ColorWhite, thickness: 0.7),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 25),

                    
                    SizedBox(
                      width: larguraCampo,
                      child: TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: GoogleFonts.poppins(),
                        maxLength: 50,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'E-mail',
                          filled: true,
                          fillColor: ColorWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    
                    SizedBox(
                      width: larguraCampo,
                      child: Text(
                        'Insira seu e-mail para receber o link de redefinição de senha.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: ColorWhite,
                          fontSize: 13,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : sendToBackend,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorWhite,
                          foregroundColor: Colors.black,
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : const Text('Enviar'),
                      ),
                    ),

                    const SizedBox(height: 15),

                    
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Text(
                        'Voltar para o login',
                        style: GoogleFonts.poppins(
                          color: ColorWhite,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                          decorationColor: ColorWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                icon: Icon(Icons.arrow_back, color: ColorWhite),
                tooltip: 'Voltar',
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}