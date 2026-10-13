import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'LoginScreen.dart';

class EnterScreen extends StatefulWidget {
  const EnterScreen({super.key});

  @override
  State<EnterScreen> createState() => _EnterScreenState();
}

class _EnterScreenState extends State<EnterScreen> {
  String nomeUsuario = 'Usuário';

  @override
  void initState() {
    super.initState();
    carregarNome();
  }

  Future<void> carregarNome() async {
    final prefs = await SharedPreferences.getInstance();
    final nome = prefs.getString('usuario');
    if (nome != null && nome.isNotEmpty) {
      setState(() {
        nomeUsuario = nome;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(color: const Color(0xFF71A7A4)),

          Positioned(
            top: -150,
            left: -(MediaQuery.of(context).size.width * 0.25),
            child: Image.asset(
              "assets/img/moedas.cima.Enter.png",
              width: MediaQuery.of(context).size.width * 1.5,
            ),
          ),
          
          Positioned(
            top: 600,
            left: -(MediaQuery.of(context).size.width * 0.25),
            child: Image.asset(
              "assets/img/moedas.baixo.Enter.png",
              width: MediaQuery.of(context).size.width * 1.5,
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  children: [
                  const SizedBox(height: 125),

                  const CircleAvatar(
                    radius: 105,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 140, color: Colors.grey),
                  ),

                  const SizedBox(height: 100),

                  Row(
                    children: [
                      const Expanded(child: Divider(color: Colors.white, thickness: 4)),
                      const SizedBox(width: 20),
                      Text(
                        "Bom dia,\n$nomeUsuario!",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 20),
                      const Expanded(child: Divider(color: Colors.white, thickness: 4)),
                    ],
                  ),

                  const SizedBox(height: 50),

                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Entrar com senha"),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Column(
                    children: [
                      Text(
                        "Relatório rápido de hoje:",
                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Text("Renda: XX,XX", style: TextStyle(color: Colors.black)),
                          Text("Gastos: XX,XX", style: TextStyle(color: Colors.black)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}