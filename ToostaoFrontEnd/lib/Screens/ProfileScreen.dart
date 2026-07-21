import 'dart:ui';
import 'package:flutter/material.dart';
import '../Widgets/ProfileHeader.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,

      appBar: AppBar(
        title: Text("Perfil", style: AppTextStyles.subtitle2,),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            ProfileHeader(usuario: usuario, email: email),

            const SizedBox(height: 40),

            ListTile(
              leading: const Icon(Icons.monetization_on_outlined, color: ColorWhite,),
              title: Text("Contas Bancárias Conectadas", style: AppTextStyles.text1),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.help, color: ColorWhite,),
              title: Text("Ajuda", style: AppTextStyles.text1),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.logout, color: ColorWhite,),
              title: Text("Sair", style: AppTextStyles.text1),
              onTap: () {},
            ),

          ],
        ),
      ),
    );
  }
}