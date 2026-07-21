import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      appBar: AppBar(
        title: const Text('Toostão'),
      ),
      body: const Center(
        child: Text('Bem-vindo à Home!'),
      ),
    );
  }
}