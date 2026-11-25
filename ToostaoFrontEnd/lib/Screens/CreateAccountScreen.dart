import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import 'dart:convert';
import 'LoginScreen.dart';
import 'package:http/http.dart' as http;
import '../Constants/ApiConfig.dart';

class CreateaccountscreenScreen extends StatefulWidget {
  const CreateaccountscreenScreen({super.key});

  @override
  State<CreateaccountscreenScreen> createState() =>
      _CreateaccountscreenScreen();
}

class _CreateaccountscreenScreen extends State<CreateaccountscreenScreen> {
  final usuarioController = TextEditingController();
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  bool senhaVisivel = false;
  bool aceitouTermos = false;

  @override
  void dispose() {
    usuarioController.dispose();
    nomeController.dispose();
    emailController.dispose();
    senhaController.dispose();
    super.dispose();
  }

  Future<void> cadastrarUsuario() async {
    final response = await http.post(
      Uri.parse(ApiConfig.url('/Controller/register')),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': usuarioController.text.trim(),
        'name': nomeController.text.trim(),
        'email': emailController.text.trim(),
        'password': senhaController.text,
      }),
    );

    Map<String, dynamic> dados;
    try {
      dados = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      mostrarErro('A API retornou uma resposta inválida.');
      return;
    }

    if (response.statusCode == 200) {
      mostrarErro(dados['message']?.toString() ??
          'Cadastro realizado. Verifique seu e-mail para confirmar a conta.');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    } else {
      mostrarErro(
          dados['message']?.toString() ?? 'Não foi possível criar a conta.');
    }
  }

  void validarCadastro() {
    String senha = senhaController.text;
    bool temNumero = RegExp(r'[0-9]').hasMatch(senha);
    bool temLetra = RegExp(r'[a-zA-Z]').hasMatch(senha);
    bool temEspecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(senha);

    if (usuarioController.text.trim().isEmpty) {
      mostrarErro('Digite um nome de usuário.');
      return;
    }

    if (nomeController.text.trim().isEmpty) {
      mostrarErro('Digite seu nome completo.');
      return;
    }

    if (emailController.text.trim().isEmpty) {
      mostrarErro('Digite um e-mail.');
      return;
    }

    if (senhaController.text.length < 12 ||
        !temLetra ||
        !temNumero ||
        !temEspecial) {
      mostrarErro(
        'A senha deve ter no mínimo 12 caracteres, uma letra, um número e um caractere especial.',
      );
      return;
    }

    if (!aceitouTermos) {
      mostrarErro('Você precisa aceitar os Termos de Uso.');
      return;
    }

    cadastrarUsuario();
  }

  void mostrarErro(String mensagem) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final larguraCampo = MediaQuery.of(context).size.width * 0.75;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -170,
              bottom: -230,
              child: IgnorePointer(
                child: Image.asset('assets/img/moeda.png', width: 700),
              ),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    const SizedBox(height: 50),

                    Text(
                      'Vamos começar\no seu cadastro!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: ColorWhite,
                      ),
                    ),

                    const SizedBox(height: 30),

                    SizedBox(
                      width: larguraCampo,
                      child: TextField(
                        controller: usuarioController,
                        maxLength: 20,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Nome de usuário',
                          filled: true,
                          fillColor: ColorWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: ColorBlackGreen,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: larguraCampo,
                      child: TextField(
                        controller: nomeController,
                        maxLength: 100,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'Nome Completo',
                          filled: true,
                          fillColor: ColorWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: ColorBlackGreen,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: larguraCampo,
                      child: TextField(
                        controller: emailController,
                        maxLength: 100,
                        decoration: InputDecoration(
                          counterText: '',
                          hintText: 'E-mail',
                          filled: true,
                          fillColor: ColorWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: ColorBlackGreen,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Padding(
                      padding: const EdgeInsets.only(left: 65),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Requisitos de uma senha forte:\n'
                          '• Mínimo 12 caracteres;\n'
                          '• Números, letras e símbolos;\n'
                          '• Apenas você saiba.',
                          style: GoogleFonts.poppins(
                            color: ColorWhite,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width: larguraCampo,
                      child: TextField(
                        controller: senhaController,
                        maxLength: 100,
                        obscureText: !senhaVisivel,
                        decoration: InputDecoration(
                          hintText: 'Senha',
                          filled: true,
                          fillColor: ColorWhite,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(
                              color: ColorBlackGreen,
                              width: 2,
                            ),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              senhaVisivel
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                senhaVisivel = !senhaVisivel;
                              });
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Padding(
                      padding: const EdgeInsets.only(left: 60),
                      child: Row(
                        children: [
                          Checkbox(
                            value: aceitouTermos,
                            activeColor: ColorWhite,
                            checkColor: ColorGreblu,
                            onChanged: (valor) {
                              setState(() {
                                aceitouTermos = valor ?? false;
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              'Li e aceito os Termos de Uso\n'
                              'e Política de Privacidade',
                              style: GoogleFonts.poppins(
                                color: ColorWhite,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    Padding(
                      padding: const EdgeInsets.only(right: 30),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SizedBox(
                          width: 180,
                          height: 45,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorGreblu,
                              elevation: 0,
                            ),
                            onPressed: validarCadastro,
                            child: const Text(
                              'Continuar',
                              style: TextStyle(
                                color: ColorWhite,
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}