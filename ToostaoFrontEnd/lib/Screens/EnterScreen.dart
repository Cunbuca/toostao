import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'MainScreen.dart';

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
      backgroundColor: const Color(0xFF639C99),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 25),

              // FOTO
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.08),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.25),
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.person_outline,
                  size: 52,
                  color: Colors.white.withOpacity(0.65),
                ),
              ),

              const SizedBox(height: 20),

              // NOME
              Text(
                'Bom dia,',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                '$nomeUsuario!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // LINHA
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.25),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Icon(
                    Icons.account_circle_outlined,
                    color: Colors.white.withOpacity(0.5),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.25),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // CARD DE ENTRADA
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.18),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.lock_outline,
                      color: Colors.white.withOpacity(0.8),
                      size: 30,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'Acesse sua conta',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      'Entre com sua senha para continuar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.6),
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MainScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.black87,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Entrar',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // RELATÓRIO
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.12),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Relatório rápido de hoje',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _informacao(
                            Icons.trending_up,
                            'Renda',
                            'XX,XX',
                          ),
                        ),

                        Container(
                          height: 35,
                          width: 1,
                          color: Colors.white.withOpacity(0.15),
                        ),

                        Expanded(
                          child: _informacao(
                            Icons.trending_down,
                            'Gastos',
                            'XX,XX',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  Widget _informacao(
    IconData icone,
    String titulo,
    String valor,
  ) {
    return Column(
      children: [
        Icon(
          icone,
          color: Colors.white.withOpacity(0.65),
          size: 20,
        ),

        const SizedBox(height: 5),

        Text(
          titulo,
          style: TextStyle(
            color: Colors.white.withOpacity(0.55),
            fontSize: 11,
          ),
        ),

        const SizedBox(height: 2),

        Text(
          valor,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}