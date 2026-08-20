import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/Colors.dart';
import '../Widgets/GlassCard.dart';
import '../Widgets/AutoCarousel.dart';

/// HOME PAGE — VERSÃO B
/// Baseada no wireframe enviado: círculo "Moeda Toostão" central, caixas
/// em efeito Liquid Glass (fosco, escuro) e um carrossel de informações
/// que gira sozinho — estilo notificação — mas pode ser arrastado
/// livremente pelo usuário a qualquer momento.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  String usuario = '';
  late final AnimationController _moedaController;
  late final Animation<double> _moedaFlutuacao;

  // TODO: substituir pelos valores reais vindos da API
  final String gastosHoje = 'XX,x';
  final String fimParcelasCartao = 'XX/XX/XX';
  final String totalPagoAluguel = 'XX,x';

  @override
  void initState() {
    super.initState();
    _moedaController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
    _moedaFlutuacao = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(
        parent: _moedaController,
        curve: Curves.easeInOut,
      ),
    );
    carregarDados();
  }

  @override
  void dispose() {
    _moedaController.dispose();
    super.dispose();
  }

  Future<void> carregarDados() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      usuario = prefs.getString('nome') ?? prefs.getString('usuario') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final safeWidth = MediaQuery.sizeOf(context).width - 40;
    final moedaSize = (safeWidth * 0.58).clamp(170.0, 220.0);

    return Scaffold(
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              SizedBox(
                height: (MediaQuery.sizeOf(context).height * 0.045).clamp(18.0, 36.0),
              ),

              // AVATAR NO CANTO — abre o perfil

              SizedBox(
                height: (MediaQuery.sizeOf(context).height * 0.07).clamp(32.0, 52.0),
              ),

              // MOEDA TOOSTÃO — elemento central de marca
              SizedBox(
                height: moedaSize + 16,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: AnimatedBuilder(
                    animation: _moedaFlutuacao,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, _moedaFlutuacao.value),
                        child: child,
                      );
                    },
                    child: Image.asset(
                      'assets/img/moedaTsemfundo.png',
                      width: moedaSize,
                      height: moedaSize,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              SizedBox(
                height: (MediaQuery.sizeOf(context).height * 0.06).clamp(28.0, 48.0),
              ),

              // CARROSSEL ESTILO NOTIFICAÇÃO — gira sozinho, mas arrastável
              AutoCarousel(
                height: 190,
                children: [
                  _cardInfo('Gastos hoje', gastosHoje),
                  _cardInfo('Fim da parcelas Cartão X', fimParcelasCartao),
                  _cardInfo('Total pago Aluguel', totalPagoAluguel),
                ],
              ),

              const SizedBox(height: 6),
              Icon(Icons.drag_handle, color: ColorWhite.withOpacity(0.25)),

              const Spacer(),


              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardInfo(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(titulo,
                style: GoogleFonts.poppins(color: ColorWhite.withOpacity(0.7), fontSize: 12)),
            const SizedBox(height: 4),
            Text(valor,
                style: GoogleFonts.poppins(
                    color: ColorWhite, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}