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
        backgroundColor: const Color(0xFF79CFCB),
        elevation: 0,

        title: Text(
          'Configurações',
          style: AppTextStyles.subtitle2.copyWith(
            color: Colors.black,
          ),
        ),

        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),

      body: const Center(
        child: Text(
          'Em desenvolvimento',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}