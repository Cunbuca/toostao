import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import 'dart:convert';
import 'HomePage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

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

  // Base da API: no navegador local use localhost; emulador Android usa 10.0.2.2
  final String apiBase = kIsWeb
      ? 'http://localhost/toostao/ApiToostao'
      : 'http://10.0.2.2/toostao/ApiToostao';

  Future<void> cadastrarUsuario() async {
    final response = await http.post(
      Uri.parse('$apiBase/index.php/Controller/cadastro'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'usuario': usuarioController.text.trim(),
        'nome': nomeController.text.trim(),
        'email': emailController.text.trim(),
        'senha': senhaController.text,
      }),
    );

    print("STATUS: ${response.statusCode}");
    print("BODY:");
    print(response.body);

    if (response.statusCode != 200) {
      mostrarErro('Erro de rede: ${response.statusCode}');
      return;
    }

    final dados = jsonDecode(response.body);

    if (response.statusCode != 200) {
      mostrarErro('Erro de rede: ${response.statusCode}');
      return;
    } else {
      if (dados['status'] == true) {
        mostrarErro('Cadastro realizado');
        if (dados != null && dados['status'] == true) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      } else {
        mostrarErro(dados['mensagem']);
      }
    }
  }

  void validarCadastro() {
    String senha = senhaController.text;
    bool temNumero = RegExp(r'[0-9]').hasMatch(senha);
    bool temLetra = RegExp(r'[a-zA-Z]').hasMatch(senha);
    bool temEspecial = RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(senha);

    if (usuarioController.text.trim().length < 1) {
      mostrarErro('Digite um nome de usuário.');
      return;
    }

    if (nomeController.text.trim().length < 1) {
      mostrarErro('Digite seu nome completo.');
      return;
    }

    if (emailController.text.trim().length < 1) {
      mostrarErro('Digite um e-mail.');
      return;
    }

    if (senhaController.text.length < 12 ||
        !RegExp(r'[a-zA-Z]').hasMatch(senha) ||
        !RegExp(r'[0-9]').hasMatch(senha) ||
        !RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(senha)) {
      mostrarErro(
        'A senha deve ter no mínimo 12 caracteres, uma letra, um número e um caractere especial.',
      );
      return;
    }

    if (!aceitouTermos) {
      mostrarErro('Você precisa aceitar os Termos de Uso.');
      return;
    }

    // Cadastro válido
    cadastrarUsuario();
  }

  void mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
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
                    width: MediaQuery.of(context).size.width * 0.75,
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
                    width: MediaQuery.of(context).size.width * 0.75,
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
                    width: MediaQuery.of(context).size.width * 0.75,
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
                    width: MediaQuery.of(context).size.width * 0.75,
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
                              aceitouTermos = valor!;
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

                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 30, top: 10),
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
                ],
              ),
            ),
            Positioned(
              left: -170,
              bottom: -230,
              child: Image.asset('assets/img/moeda.png', width: 700),
            ),
          ],
        ),
      ),
    );
  }
}
