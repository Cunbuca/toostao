import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/AutoCarousel.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {

  String usuario = '';

  late final AnimationController _moedaController;
  late final Animation<double> _moedaFlutuacao;

  // TODO: substituir pelos valores reais vindos da API
  final String gastosHoje = 'XX,XX';
  final String fimParcelasCartao = 'XX/XX/XX';
  final String totalPagoAluguel = 'XX,XX';

  @override
  void initState() {
    super.initState();

    _moedaController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);

    _moedaFlutuacao = Tween<double>(
      begin: -5,
      end: 5,
    ).animate(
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
      usuario =
          prefs.getString('nome') ??
          prefs.getString('usuario') ??
          '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final moedaSize =
        (MediaQuery.sizeOf(context).width * 0.55)
            .clamp(170.0, 220.0);

    return Scaffold(
      backgroundColor: const Color(0xFF639C99),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),

          child: Column(
            children: [

              const SizedBox(height: 20),

              // SAUDAÇÃO
              Row(
                children: [
                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.5),
                      thickness: 2,
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    child: Text(
                      usuario.isEmpty
                          ? 'Bom dia!'
                          : 'Bom dia, $usuario!',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Divider(
                      color: Colors.white.withOpacity(0.5),
                      thickness: 2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              // MOEDA
              AnimatedBuilder(
                animation: _moedaFlutuacao,

                builder: (context, child) {
                  return Transform.translate(
                    offset: Offset(
                      0,
                      _moedaFlutuacao.value,
                    ),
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

              const SizedBox(height: 20),

              // TÍTULO
              const Text(
                'Resumo financeiro',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              // CARROSSEL
              AutoCarousel(
                height: 165,

                children: [
                  _cardInfo(
                    Icons.account_balance_wallet_outlined,
                    'Gastos hoje',
                    gastosHoje,
                  ),

                  _cardInfo(
                    Icons.credit_card_outlined,
                    'Fim das parcelas',
                    fimParcelasCartao,
                  ),

                  _cardInfo(
                    Icons.home_outlined,
                    'Total pago aluguel',
                    totalPagoAluguel,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Icon(
                Icons.drag_handle,
                color: Colors.white.withOpacity(0.5),
              ),

              const SizedBox(height: 20),

              // OUTRAS INFORMAÇÕES
              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(16),

                decoration: BoxDecoration(
                  color: const Color(0xFF79CFCB),

                  border: Border.all(
                    color: Colors.black87,
                  ),

                  borderRadius: BorderRadius.circular(9),
                ),

                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.black87,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Acompanhe seus gastos e organize '
                        'sua vida financeira.',
                        style: AppTextStyles.text1.copyWith(
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardInfo(
    IconData icone,
    String titulo,
    String valor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 4,
      ),

      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 12,
        ),

        decoration: BoxDecoration(
          color: const Color(0xFF79CFCB),

          border: Border.all(
            color: Colors.black87,
          ),

          borderRadius: BorderRadius.circular(9),
        ),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(
              icone,
              size: 30,
              color: Colors.black87,
            ),

            const SizedBox(height: 8),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              valor,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}