import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class IncomeScreen extends StatelessWidget {
  const IncomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      body: const Center(
        child: Text("Análise de renda"),
      ),
    );
  }
}