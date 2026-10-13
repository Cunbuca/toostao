import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'CreateAccountScreen.dart';
import 'MainScreen.dart';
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

  bool senhaVisivel = false;

  // Base da API: no navegador local use localhost; emulador Android usa 10.0.2.2
  final String apiBase = kIsWeb
      ? 'http://localhost/toostao/ApiToostao'
      : 'http://10.0.2.2/toostao/ApiToostao';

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
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $tokenSalvo',
        },
        body: jsonEncode({}),
      );

      if (response.statusCode == 200) {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
          );
        }
        return;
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
        'email': emailController.text.trim(),
        'password': senhaController.text,
      }),
    );
    if (response.statusCode != 200) {
      String mensagem = 'Não foi possível entrar. Verifique seus dados.';
      try {
        final erro = jsonDecode(response.body);
        mensagem = erro['message']?.toString() ?? mensagem;
      } catch (_) {}
      mostrarErro(mensagem);
      return;
    }

    final dados = jsonDecode(response.body);
    final token = dados['new_token']?.toString();

    if (token != null && token.isNotEmpty) {
      await prefs.setString('token', token);
      await prefs.setString('email', emailController.text.trim());
      if (dados['user_id'] != null) {
        await prefs.setString('user_id', dados['user_id'].toString());
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    } else {
      mostrarErro(dados['message']?.toString() ?? 'Erro ao fazer login.');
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/img/logo-branca.png',
              fit: BoxFit.contain,
              height: 190,
              width: 300,
            ),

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
            TextButton(
              onPressed: () {},
              child: Text(
                'Não lembro a minha\nsenha',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  decoration: TextDecoration.underline,
                  decorationColor: ColorWhite,
                  color: ColorWhite,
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
    );
  }
}
