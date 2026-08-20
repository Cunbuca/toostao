import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Widgets/ProfileHeader.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import 'EnterScreen.dart';
import 'SettingsScreen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String usuario = '';
  String email = '';

  @override
  void initState() {
    super.initState();
    carregarDados();
  }

  Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      usuario = prefs.getString('usuario') ?? '';
      email = prefs.getString('email') ?? '';
    });
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('usuario');
    await prefs.remove('nome');
    await prefs.remove('email');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const EnterScreen(),
      ),
      (route) => false,
    );
  }

  Widget botaoMenu({
  required String texto,
  required VoidCallback onTap,
  bool pequeno = false,
  double largura = 200,
}) {
  return SizedBox(
    width: largura,
    height: 42,
    child: OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        backgroundColor: const Color(0xFF79CFCB),
        foregroundColor: Colors.black87,
        side: const BorderSide(
          color: Colors.black54,
          width: 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          texto,
          maxLines: 1,
          style: const TextStyle(
            fontSize: 13,
          ),
        ),
      ),
    ),
  );
}

  Widget opcaoMenu({
    required IconData icone,
    required String texto,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 5,
          ),
          child: Column(
            children: [
              Icon(
                icone,
                size: 24,
                color: Colors.black87,
              ),

              const SizedBox(height: 5),

              Text(
                texto,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF639C99),

      appBar: AppBar(
        backgroundColor: const Color(0xFF79CFCB),
        elevation: 0,
        title: Text(
          'Perfil',
          style: AppTextStyles.subtitle2.copyWith(
            color: Colors.black,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [

            const SizedBox(height: 10),

            // FOTO + USUÁRIO + EMAIL
            ProfileHeader(
              usuario: usuario,
              email: email,
            ),

            const SizedBox(height: 12),

            // SETA DO PERFIL
            InkWell(
              onTap: () {},
              child: const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 5,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Icon(
                      Icons.chevron_right,
                      size: 25,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
            ),

            const Divider(
              height: 20,
              color: Colors.black26,
            ),

            const SizedBox(height: 15),

            // VERIFICAÇÃO DE DUAS ETAPAS
            botaoMenu(
              texto: 'Verificação de duas etapas',
              onTap: () {},
            ),

            const SizedBox(height: 8),

            // MENU PRINCIPAL
            Container(
              margin: const EdgeInsets.symmetric(
                horizontal: 15,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF79CFCB),
                border: Border.all(
                  color: Colors.black87,
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                children: [

                  opcaoMenu(
                    icone: Icons.account_balance_outlined,
                    texto: 'Bancos\nvinculados',
                    onTap: () {},
                  ),

                  opcaoMenu(
                    icone: Icons.credit_card_outlined,
                    texto: 'Meus\nlimites',
                    onTap: () {},
                  ),

                  opcaoMenu(
                    icone: Icons.insert_chart_outlined,
                    texto: 'Informe de\nrendimentos',
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // CONFIGURAÇÕES
            botaoMenu(
            texto: 'Configurações do app',
            onTap: () {
              Navigator.push(
              context,
                MaterialPageRoute(
                builder: (context) => const SettingsScreen(),
              ),
            );
          },
        ),

            const SizedBox(height: 6),

            // AJUDA
            botaoMenu(
              texto: 'Central de ajuda',
              onTap: () {},
              pequeno: true,
            ),

            const SizedBox(height: 6),

            // DESCONECTAR
            SizedBox(
              width: 150,
              height: 30,
              child: OutlinedButton(
                onPressed: logout,
                style: OutlinedButton.styleFrom(
                backgroundColor: Colors.grey[300],
                foregroundColor: Colors.black87,
                side: const BorderSide(
                  color: Colors.grey,
                ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'Desconectar conta',
                  style: TextStyle(
                    fontSize: 10,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}