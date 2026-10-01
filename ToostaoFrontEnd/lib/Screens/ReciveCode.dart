import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import 'dart:convert';
import 'SendCode.dart';
import 'HomePage.dart';
import 'LoginScreen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class VerifyCodeScreen extends StatefulWidget {
  final String Email;

  const VerifyCodeScreen({super.key, required this.Email});

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final List<TextEditingController> controllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final TextEditingController senhaController = TextEditingController();

  bool senhaVisivel = false;

  bool isLoading = false;

  // Base da API: no navegador local use localhost; emulador Android usa 10.0.2.2
  final String apiBase = kIsWeb ? 'http://localhost' : 'http://10.0.2.2';

  Future<void> verifyCode() async {
    final codigo = controllers.map((c) => c.text).join();
    
    final response = await http.post(
      Uri.parse('$apiBase/toostao/ApiToostao/index.php/Controller/ResetPassword'),

      headers: {'Content-Type': 'application/json'},

      body: jsonEncode({
        'Codigo': codigo,
        'Senha': senhaController.text,
        'Email': widget.Email,
      }),
    );

    final dados = jsonDecode(response.body);

    if (response.statusCode != 200) {
      mostrarErro('Erro de rede: ${response.statusCode}');
      return;
    } else {
      if (dados['status'] == true) {
        mostrarErro('Senha alterada com sucesso!');

        if (dados != null && dados['status'] == true) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      } else {
        mostrarErro(dados['mensagem']);
      }
    }
  }

  void mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
    );
  }

  void resendCode() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const ForgotPasswordPage()),
    );
  }

  @override
  void dispose() {
    for (final controller in controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget codeBox(int index) {
    return SizedBox(
      width: 42,
      height: 50,
      child: TextField(
        controller: controllers[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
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
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 25),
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

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      6,
                      (index) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: codeBox(index),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    "Insira o código de redefinição de senha",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),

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

                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    "Não recebeu seu código?",
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),

                  GestureDetector(
                    onTap: resendCode,
                    child: const Text(
                      "Reenviar código",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),

                  const Spacer(),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Text(
                          "Voltar",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.5,
                        height: 45,
                        child: ElevatedButton(
                          onPressed: verifyCode,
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
