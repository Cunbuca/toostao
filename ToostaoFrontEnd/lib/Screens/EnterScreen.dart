import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class EnterScreen extends StatelessWidget {
  const EnterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // background
             Container(
              color: const Color(0xFF71A7A4),
            ),

 Positioned(
  top: -150,
  left: -(MediaQuery.of(context).size.width * 0.25), // desloca para a esquerda
  child: Image.asset(
    "assets/img/moedas.cima.Enter.png",
    width: MediaQuery.of(context).size.width * 1.5,
  ),
),

Positioned(
  top: 600,
  left: -(MediaQuery.of(context).size.width * 0.25), // desloca para a esquerda
  child: Image.asset(
    "assets/img/moedas.baixo.Enter.png",
    width: MediaQuery.of(context).size.width * 1.5,
  ),
),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const SizedBox(height: 125),

                  // Avatar do User
                  const CircleAvatar(
                    radius: 105,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 140,
                      color: Colors.grey,
                    ),
                  ),

                  const SizedBox(height: 100),

                  // Bom dia
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: Colors.white,
                          thickness: 4,
                        ),
                      ),
                      
                      const SizedBox(width: 20),
                      Text(
                        "Bom dia,\nUsuário!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 20),
                      const Expanded(
                        child: Divider(
                          color: Colors.white,
                          thickness: 4,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 50),

                  // Botão de senha
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text("Entrar com senha"),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Botão de biometria
                  SizedBox(
                    width: 200,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text("Entrar com biometria"),
                    ),
                  ),

                  const Spacer(),

                  // Relatório
                  Column(
                    children: [
                      const Text(
                        "Relatório rápido de hoje:",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceEvenly,
                        children: const [
                          Text(
                            "Renda: XX,XX",
                            style: TextStyle(color: Colors.white),
                          ),
                          Text(
                            "Gastos: XX,XX",
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        "Data atual",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}