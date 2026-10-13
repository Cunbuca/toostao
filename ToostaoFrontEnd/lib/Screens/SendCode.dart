import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import 'dart:convert';
import 'LoginScreen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();

  bool isLoading = false;

  // Base da API: no navegador local use localhost; emulador Android usa 10.0.2.2
  final String apiBase = kIsWeb ? 'http://localhost/toostao/ApiToostao' : 'http://10.0.2.2/toostao/ApiToostao';

  Future<void> sendToBackend() async {
    if (emailController.text.trim().isEmpty) {
      mostrarErro('Digite um e-mail.');
      return;
    }

    final response = await http.post(
      Uri.parse('$apiBase/index.php/Controller/requestPasswordReset'),

      headers: {'Content-Type': 'application/json'},

      body: jsonEncode({'email': emailController.text.trim()}),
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
          'Se o e-mail estiver cadastrado e confirmado, você receberá um link para redefinir a senha.');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      mostrarErro(dados['message']?.toString() ?? 'Não foi possível solicitar a redefinição.');
    }
  }

  void mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFF73A7A5);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 35, vertical: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 50),

                  const Center(
                    child: Text(
                      "Redefina a sua\nsenha",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: "E-mail",
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    "Insira seu e-mail para receber o\ncódigo de redefinição de senha",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const Spacer(),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                        },
                        child: const Text(
                          "Voltar",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      // BOTÃO
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.5,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: sendToBackend,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorWhite,
                            foregroundColor: Colors.black,
                          ),
                          child: Text('Enviar'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),

            // Decoração inferior
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                height: 90,
                width: double.infinity,
                child: CustomPaint(painter: BottomWavePainter()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BottomWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grayPaint = Paint()..color = const Color(0xFFC7D1D4);
    final yellowPaint = Paint()..color = const Color(0xFFCDBA5A);

    Path grayPath = Path()
      ..moveTo(0, 50)
      ..quadraticBezierTo(size.width * 0.25, 10, size.width * 0.5, 45)
      ..quadraticBezierTo(size.width * 0.75, 80, size.width, 40)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(grayPath, grayPaint);

    Path yellowPath = Path()
      ..moveTo(0, 55)
      ..lineTo(55, 25)
      ..lineTo(100, 35)
      ..lineTo(135, 42)
      ..lineTo(170, 75)
      ..lineTo(210, 45)
      ..lineTo(255, 30)
      ..lineTo(size.width, 45)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(yellowPath, yellowPaint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
