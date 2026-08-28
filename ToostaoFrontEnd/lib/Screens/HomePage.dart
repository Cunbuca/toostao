import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Widgets/AutoCarousel.dart';
import '../Services/PluggyServicesDART.dart';
import 'ConnectBankScreen.dart';
import 'TransactionsPage.dart';

/// HOME PAGE
/// Visual baseado no wireframe (moeda "Toostão" central, cards em efeito
/// vidro fosco e carrossel que gira sozinho mas é arrastável), com os
/// dados vindos de verdade da Pluggy (saldo, gastos de hoje, contas).
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final PluggyService pluggyService = PluggyService();

  late final AnimationController _moedaController;
  late final Animation<double> _moedaFlutuacao;

  bool carregando = true;
  List contas = [];
  double saldoTotal = 0;
  double gastosHoje = 0;

  @override
  void initState() {
    super.initState();
    _moedaController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat(reverse: true);
    _moedaFlutuacao = Tween<double>(begin: -5, end: 5).animate(
      CurvedAnimation(parent: _moedaController, curve: Curves.easeInOut),
    );
    carregarDados();
  }

  @override
  void dispose() {
    _moedaController.dispose();
    super.dispose();
  }

  Future<void> carregarDados() async {
    setState(() {
      carregando = true;
    });

    try {
      final resultado = await pluggyService.buscarContas();

      double saldo = 0;
      double gastos = 0;
      final hoje = DateTime.now();

      for (final conta in resultado) {
        saldo += (conta['balance'] ?? 0).toDouble();

        final accountId = conta['id'].toString();
        final transacoes = await pluggyService.buscarTransacoes(accountId);

        for (final t in transacoes) {
          final dataStr = t['date'];
          final valor = (t['amount'] ?? 0).toDouble();

          if (dataStr == null) continue;

          try {
            final data = DateTime.parse(dataStr);
            final ehHoje = data.year == hoje.year &&
                data.month == hoje.month &&
                data.day == hoje.day;

            if (ehHoje && valor < 0) {
              gastos += valor.abs();
            }
          } catch (_) {
            // data em formato inesperado, ignora essa transação
          }
        }
      }

      setState(() {
        contas = resultado;
        saldoTotal = saldo;
        gastosHoje = gastos;
      });
    } catch (e) {
      print("Erro contas: $e");
    } finally {
      setState(() {
        carregando = false;
      });
    }
  }

  Future<void> conectarBanco() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConnectBankScreen()),
    );
    carregarDados();
  }

  @override
  Widget build(BuildContext context) {
    final safeWidth = MediaQuery.sizeOf(context).width - 40;
    final moedaSize = (safeWidth * 0.58).clamp(170.0, 220.0);

    return Scaffold(
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: carregando
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: carregarDados,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    SizedBox(
                      height:
                          (MediaQuery.sizeOf(context).height * 0.045)
                              .clamp(18.0, 36.0),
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
                      height:
                          (MediaQuery.sizeOf(context).height * 0.04)
                              .clamp(16.0, 32.0),
                    ),

                    // CARROSSEL ESTILO NOTIFICAÇÃO — dados reais
                    AutoCarousel(
                      height: 190,
                      children: [
                        _cardInfo(
                          'Saldo total',
                          'R\$ ${saldoTotal.toStringAsFixed(2)}',
                        ),
                        _cardInfo(
                          'Gastos hoje',
                          'R\$ ${gastosHoje.toStringAsFixed(2)}',
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),
                    Center(
                      child: Icon(
                        Icons.drag_handle,
                        color: ColorWhite.withOpacity(0.25),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // CONTAS CONECTADAS
                    if (contas.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: GlassCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.account_balance,
                                size: 64,
                                color: ColorWhite.withOpacity(0.85),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                "Nenhum banco conectado",
                                style: AppTextStyles.text1,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: conectarBanco,
                                child: const Text("Conectar banco"),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...contas.map((conta) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(
                                Icons.account_balance_wallet,
                                color: ColorWhite,
                              ),
                              title: Text(
                                conta['name'] ?? "Conta",
                                style: GoogleFonts.poppins(
                                  color: ColorWhite,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                "Saldo: R\$ ${conta['balance'] ?? 0}",
                                style: GoogleFonts.poppins(
                                  color: ColorWhite.withOpacity(0.7),
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.receipt_long,
                                  color: ColorWhite,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          TransactionsPage(conta: conta),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        );
                      }),

                    const SizedBox(height: 30),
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
            Text(
              titulo,
              style: GoogleFonts.poppins(
                color: ColorWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              valor,
              style: GoogleFonts.poppins(
                color: ColorWhite,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
