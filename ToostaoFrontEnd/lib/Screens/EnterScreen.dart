import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'LoginScreen.dart';
import '../Services/FinanceData.dart';
import '../Services/UserSession.dart';

class EnterScreen extends StatefulWidget {
  const EnterScreen({super.key});

  @override
  State<EnterScreen> createState() => _EnterScreenState();
}

class _EnterScreenState extends State<EnterScreen> {
  String nomeUsuario = 'Usuário';
  double? rendaHoje;   // null = ainda sem dados
  double? gastosHoje;

  @override
  void initState() {
    super.initState();
    carregarNome();
    FinanceData.versao.addListener(carregarRelatorio);
  }

  @override
  void dispose() {
    FinanceData.versao.removeListener(carregarRelatorio);
    super.dispose();
  }

  Future<void> carregarNome() async {
    final nome = await UserSession.nomeDeUsuario();
    if (!mounted) return;
    if (nome.isNotEmpty) {
      setState(() => nomeUsuario = nome);
    }
  }

  Future<void> carregarRelatorio() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null || token.isEmpty) return; // sem sessão: mantém "—"

    try {
      final dados = await FinanceData.carregar();
      final hoje = DateTime.now();
      if (!mounted) return;
      setState(() {
        rendaHoje = dados.entradasDoDia(hoje);
        gastosHoje = dados.gastosDoDia(hoje);
      });
    } catch (_) {}
    
  }

  String _moeda(double? v) =>
      v == null ? '—' : 'R\$ ${v.toStringAsFixed(2).replaceAll('.', ',')}';

  String _saudacao() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Bom dia';
    if (h < 18) return 'Boa tarde';
    return 'Boa noite';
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
                        "${_saudacao()},\n$nomeUsuario!",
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