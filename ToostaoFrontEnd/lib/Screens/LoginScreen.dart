import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'CreateAccountScreen.dart';
import '../Constants/Colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool senhaVisivel = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Toostão',
      home: Scaffold(
        backgroundColor: ColorGreblu,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/moeda.png',
                width: 900,
              ),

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
                      style: GoogleFonts.poppins(
                        color: ColorWhite,
                      ),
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
                  )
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
                  onPressed: () {},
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
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                    children: const [
                      TextSpan(
                        text: 'Não possui uma conta?\n',
                      ),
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
              )
            ],
          ),
        ),
      ),
    );
  }
}