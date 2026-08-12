import 'dart:ui';
import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,

      appBar: AppBar(
        title: Text("Perfil"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            const CircleAvatar(
              backgroundColor: Color.fromARGB(255, 206, 206, 206),
              radius: 80,
              child: Icon (Icons.person, size: 110, color: Colors.grey,),
            ),

            const SizedBox(height: 20),

            Text(
              "Usuário",
              style: AppTextStyles.title1,
            ),

            const SizedBox(height: 40),

            ListTile(
              leading: const Icon(Icons.settings, color: ColorWhite,),
              title: Text("Configurações", style: AppTextStyles.texto1),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.help, color: ColorWhite,),
              title: Text("Ajuda", style: AppTextStyles.texto1),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.logout, color: ColorWhite,),
              title: Text("Sair", style: AppTextStyles.texto1),
              onTap: () {},
            ),

          ],
        ),
      ),
    );
  }
}