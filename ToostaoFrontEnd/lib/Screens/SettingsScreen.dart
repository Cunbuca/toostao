import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,

      appBar: AppBar(
        title: Text("Configurações", style: AppTextStyles.subtitle2,),
      ),

      body: const Center(
        child: Text("Em desenvolvimento"),
      ),

    );
  }
}