import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      body: const Center(
        child: Text("Tela de Gastos"),
      ),
    );
  }
}