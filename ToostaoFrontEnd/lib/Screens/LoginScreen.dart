import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'CreateAccountScreen.dart';
import 'SendCode.dart';
import 'HomePage.dart';
import '../Constants/Colors.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();
  final GlobalKey<ScaffoldMessengerState> _scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  bool senhaVisivel = false;

  // Base da API: no navegador local use localhost; emulador Android usa 10.0.2.2
  final String apiBase = 'http://localhost/toostao/ApiToostao';

  @override
  void initState() {
    super.initState();
    VerificarToken();
  }

  Future<void> VerificarToken() async {
    final prefs = await SharedPreferences.getInstance();
    final tokenSalvo = prefs.getString('token');

    if (tokenSalvo != null && tokenSalvo.isNotEmpty) {
      final response = await http.post(
        Uri.parse('$apiBase/index.php/Controller/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'Email': '', // Vazio porque validação automática não precisa de email
          'Senha': '', // Vazio porque validação automática não precisa de senha
          'Token': tokenSalvo,
        }),
      );

      if (response.statusCode == 200) {
        final dados = jsonDecode(response.body);
        if (dados['status'] == true) {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          }
          return;
        }
      }

      // Se o servidor respondeu algo diferente de sucesso, o token expirou
      await prefs.remove('token');
    }
  }

  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();

    final response = await http.post(
      Uri.parse('$apiBase/index.php/Controller/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Email': emailController.text.trim(),
        'Senha': senhaController.text,
        'Token': '',
      }),
    );

    if (response.statusCode != 200) {
      mostrarErro('Erro de rede: ${response.statusCode}');
      return;
    }

    final dados = jsonDecode(response.body);

    if (dados['status'] == true) {
      if (dados['Token'] != null) {
        await prefs.setString('token', dados['Token']);
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } else {
      await prefs.remove('token');
      mostrarErro(dados['mensagem'] ?? 'Erro ao fazer login.');
    }
  }

  void validarLogin() {
    final email = emailController.text.trim();
    final senha = senhaController.text.trim();

    if (email.isEmpty) {
      mostrarErro('Digite um e-mail.');
      return;
    }

    if (senha.isEmpty) {
      mostrarErro('Digite a senha.');
      return;
    }
    login();
  }

  void mostrarErro(String mensagem) {
    _scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toostão',
      scaffoldMessengerKey: _scaffoldMessengerKey,
      home: Scaffold(
        backgroundColor: ColorGreblu,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/moeda.png', width: 900),

              // LOGO
              SizedBox(height: 30),

              // TÍTULO
              Text(
                'Olá, como\npodemos ajudar?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: ColorWhite,
                ),
              ),

              SizedBox(height: 25),

              // LINHAS + TEXTO
              Row(
                children: [
                  Expanded(child: Divider(color: ColorWhite, thickness: 0.7)),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      'Acesse sua conta.',
                      style: GoogleFonts.poppins(color: ColorWhite),
                    ),
                  ),

                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Divider(color: ColorWhite, thickness: 0.7),
                    ),
                  ),
                ],
              ),

              SizedBox(height: 25),

              // EMAIL
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.7,
                child: TextField(
                  controller: emailController,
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

              SizedBox(height: 10),

              // SENHA
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.7,
                child: TextField(
                  controller: senhaController,
                  style: GoogleFonts.poppins(),
                  obscureText: !senhaVisivel,
                  decoration: InputDecoration(
                    hintText: 'Senha',
                    filled: true,
                    fillColor: ColorWhite,

                    suffixIcon: IconButton(
                      icon: Icon(
                        senhaVisivel ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          senhaVisivel = !senhaVisivel;
                        });
                      },
                    ),

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10),

              // ESQUECI SENHA
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordPage(),
                    ),
                  );
                },
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    children: const [
                      TextSpan(text: 'Não lembro a minha\nsenha'),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 10),

              // BOTÃO
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.5,
                height: 45,
                child: ElevatedButton(
                  onPressed: validarLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorWhite,
                    foregroundColor: Colors.black,
                  ),
                  child: Text('Entrar'),
                ),
              ),

              SizedBox(height: 15),

              // CADASTRO
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CreateaccountscreenScreen(),
                    ),
                  );
                },
                child: RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    children: const [
                      TextSpan(text: 'Não possui uma conta?\n'),
                      TextSpan(
                        text: 'Cadastre-se.',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
