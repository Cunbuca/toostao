import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import 'NewBankAccountScreen.dart';

/// TELA "RITMO DE GASTOS"
/// Sem AppBar/header próprio — vive dentro da "casca" (shell) que já
/// fornece o topo e a bottom nav.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  // Lista de contas cadastradas — hoje começa com as duas de exemplo.
  // Quando plugar dados reais, troque isso por algo vindo do PluggyService.
  final List<Map<String, String>> _contas = [
    {'banco': 'Banco X', 'tipo': 'Conta Corrente', 'valor': 'R\$ 0.00'},
    {'banco': 'Banco Y', 'tipo': 'Conta Corrente', 'valor': 'R\$ 0.00'},
  ];

  Future<void> _adicionarConta() async {
    final novaConta = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(builder: (_) => const NewBankAccountScreen()),
    );

    if (novaConta != null) {
      setState(() {
        _contas.add(novaConta);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorGreblu,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 12),
          _buildRitmoGastosCard(),
          const SizedBox(height: 20),
          _buildContasCorrentesCard(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildRitmoGastosCard() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ritmo de gastos',
            style: GoogleFonts.poppins(
              color: ColorWhite.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'R\$ 0.00',
            style: GoogleFonts.poppins(
              color: ColorWhite,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: 60,
            height: 20,
            decoration: BoxDecoration(
              color: ColorWhite.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.show_chart, size: 14, color: ColorWhite.withOpacity(0.8)),
          ),
          const SizedBox(height: 14),
          AspectRatio(
            aspectRatio: 1.6,
            child: CustomPaint(
              painter: _ChartPlaceholderPainter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContasCorrentesCard() {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contas Correntes',
            style: GoogleFonts.poppins(
              color: ColorWhite.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'R\$ 0.00',
            style: GoogleFonts.poppins(
              color: ColorWhite,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),

          // Lista dinâmica de contas
          ..._contas.map((conta) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildContaItem(
                conta['banco']!,
                conta['tipo']!,
                conta['valor']!,
              ),
            );
          }),

          // BOTÃO ADICIONAR CONTA — logo abaixo das contas cadastradas
          GestureDetector(
            onTap: _adicionarConta,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: ColorWhite.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add, size: 18, color: ColorWhite),
                  const SizedBox(width: 6),
                  Text(
                    'Adicionar conta',
                    style: GoogleFonts.poppins(
                      color: ColorWhite,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Divider(height: 28, color: ColorWhite.withOpacity(0.2)),
          Text(
            '${_contas.length} Contas Cadastradas',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: ColorWhite.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContaItem(String banco, String tipo, String valor) {
    return Row(
      children: [
        Icon(Icons.account_balance, color: ColorWhite, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                banco,
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                tipo,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: ColorWhite.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
        Text(
          valor,
          style: GoogleFonts.poppins(
            color: ColorWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ChartPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ColorWhite.withOpacity(0.3)
      ..strokeWidth = 1;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    canvas.drawLine(Offset(0, 0), Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}