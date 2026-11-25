import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'CreateAccountScreen.dart';
import 'MainScreen.dart';
import '../Constants/Colors.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/ApiConfig.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController senhaController = TextEditingController();

  bool senhaVisivel = false;

  String? extrairNome(dynamic dados) {
    if (dados is! Map) return null;

    const chaves = ['username', 'name', 'Nome', 'nome', 'Username', 'Name'];

    for (final chave in chaves) {
      final valor = dados[chave];
      if (valor != null && valor.toString().trim().isNotEmpty) {
        return valor.toString().trim();
      }
    }

    
    for (final aninhado in ['user', 'usuario', 'data', 'dados']) {
      final sub = dados[aninhado];
      if (sub is Map) {
        final nome = extrairNome(sub);
        if (nome != null) return nome;
      }
    }
    return null;
  }

  Future<void> login() async {
    final prefs = await SharedPreferences.getInstance();
    final response = await http.post(
      Uri.parse(ApiConfig.url('/Controller/login')),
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

    
    if (kDebugMode) {
      debugPrint('LOGIN RESPONSE: ${response.body}');
    }

    final token = dados['new_token']?.toString();

    if (token != null && token.isNotEmpty) {
      await prefs.setString('token', token);
      await prefs.setString('email', emailController.text.trim());

      if (dados['user_id'] != null) {
        await prefs.setString('user_id', dados['user_id'].toString());
      }

      final nome = extrairNome(dados);
      if (nome != null) {
        
        await prefs.setString('username', nome);
        await prefs.setString('name', nome);
      } else {
        
        await prefs.remove('username');
        await prefs.remove('name');
      }

      if (kDebugMode) {
        debugPrint('NOME SALVO: ${prefs.getString('username')}');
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
