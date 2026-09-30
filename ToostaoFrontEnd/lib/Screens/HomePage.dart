import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Services/PluggyServicesDART.dart';
import 'ConnectBankScreen.dart';
import 'TransactionsPage.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';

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
    if (!mounted) return;

    setState(() {
      carregando = true;
    });

    try {
      final resultado = await pluggyService.buscarContas();

      double saldo = 0;
      double gastos = 0;
      final hoje = DateTime.now();

      for (final conta in resultado) {
        // Trata balance se vier como int, double ou null
        final dynamic rawBalance = conta['balance'];
        if (rawBalance != null) {
          saldo += double.tryParse(rawBalance.toString()) ?? 0.0;
        }

        final accountId = conta['id']?.toString();
        if (accountId == null) continue;

        try {
          final transacoes = await pluggyService.buscarTransacoes(accountId);

          for (final t in transacoes) {
            final dataStr = t['date']?.toString();
            final dynamic rawAmount = t['amount'];

            if (dataStr == null || rawAmount == null) continue;

            final valor = double.tryParse(rawAmount.toString()) ?? 0.0;
            final data = DateTime.tryParse(dataStr);

            if (data != null) {
              final ehHoje =
                  data.year == hoje.year &&
                  data.month == hoje.month &&
                  data.day == hoje.day;

              if (ehHoje && valor < 0) {
                gastos += valor.abs();
              }
            }
          }
        } catch (e) {
          debugPrint("Erro ao buscar transações da conta $accountId: $e");
        }
      }

      if (mounted) {
        setState(() {
          contas = resultado;
          saldoTotal = saldo;
          gastosHoje = gastos;
        });
      }
    } catch (e) {
      debugPrint("Erro ao carregar contas: $e");
    } finally {
      if (mounted) {
        setState(() {
          carregando = false;
        });
      }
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
                      height: (MediaQuery.sizeOf(context).height * 0.045).clamp(
                        18.0,
                        36.0,
                      ),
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
                      height: (MediaQuery.sizeOf(context).height * 0.04).clamp(
                        16.0,
                        32.0,
                      ),
                    ),

                    // CARROSSEL ESTILO NOTIFICAÇÃO — dados reais
                    Row(
                      children: [
                        // Card de Saldo Total
                        Expanded(
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Saldo Completo',
                                      style: GoogleFonts.poppins(
                                        color: ColorWhite.withOpacity(0.9),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w500,
                                      
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: _AutoPlayRiveIcon(
                                        riveIcon: RiveIcon.graph,
                                        width: 38,
                                        height: 38,
                                        color: Colors.black,
                                        strokeWidth: 3,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'R\$ ${saldoTotal.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    color: ColorWhite,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Card de Gastos de Hoje
                        Expanded(
                          child: GlassCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Gastos de Hoje',
                                      style: GoogleFonts.poppins(
                                        color: ColorWhite.withOpacity(0.9),
                                        fontSize: 17,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: _AutoPlayRiveIcon(
                                        riveIcon: RiveIcon.cart,
                                        width: 38,
                                        height: 38,
                                        color: Colors.black,
                                        strokeWidth: 3,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'R\$ ${gastosHoje.toStringAsFixed(2)}',
                                  style: GoogleFonts.poppins(
                                    color: ColorWhite,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // CONTAS CONECTADAS
                    if (contas.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: GlassCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: ColorWhite.withOpacity(0.08),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.account_balance_outlined,
                                  size: 48,
                                  color: ColorWhite.withOpacity(0.9),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                "Nenhum banco conectado",
                                style: AppTextStyles.text1.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Conecte suas contas para gerenciar seu saldo.",
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: ColorWhite.withOpacity(0.6),
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: conectarBanco,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ColorWhite,
                                  foregroundColor: Colors.black87,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                icon: const Icon(Icons.add, size: 18),
                                label: Text(
                                  "Conectar banco",
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: contas.length,
                        itemBuilder: (context, index) {
                          final conta = contas[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: GlassCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: ColorWhite.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),                                   
                                      child: _AutoPlayRiveIcon(
                                        riveIcon: RiveIcon.card,
                                        width: 45,
                                        height: 45,
                                        color: Colors.black,
                                        strokeWidth: 3,
                                      ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          conta['name'] ?? "Conta",
                                          style: GoogleFonts.poppins(
                                            color: ColorWhite,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          "Saldo: R\$ ${conta['balance'] ?? '0,00'}",
                                          style: GoogleFonts.poppins(
                                            color: ColorWhite.withOpacity(0.7),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(20),
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                TransactionsPage(conta: conta),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 6,
                                        ),
                                        decoration: BoxDecoration(
                                          color: ColorWhite.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.receipt_long_rounded,
                                              color: ColorWhite,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              "Extrato",
                                              style: GoogleFonts.poppins(
                                                color: ColorWhite,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Ícone Rive que liga o parâmetro "active" assim que o arquivo .riv carrega
/// e desliga de novo depois de [playDuration] — reproduzindo exatamente o
/// mesmo comportamento que o pacote usa no toque (rive_icon_widget.dart /
/// rive_animated_icon.dart), só que disparado sozinho, sem precisar de toque.
class _AutoPlayRiveIcon extends StatefulWidget {
  const _AutoPlayRiveIcon({
    required this.riveIcon,
    this.width = 24,
    this.height = 24,
    this.color = Colors.black,
    this.strokeWidth = 3,
    this.playDuration = const Duration(seconds: 1),
  });

  final RiveIcon riveIcon;
  final double width;
  final double height;
  final Color color;
  final double strokeWidth;
  final Duration playDuration;

  @override
  State<_AutoPlayRiveIcon> createState() => _AutoPlayRiveIconState();
}

class _AutoPlayRiveIconState extends State<_AutoPlayRiveIcon> {
  late final RiveAsset _icon;

  @override
  void initState() {
    super.initState();
    _icon = widget.riveIcon.getRiveAsset();
    _waitLoadThenSchedule();
  }

  /// [viewModelInstance] só existe depois que o RiveIconWidget termina de
  /// carregar o .riv de verdade (pode levar mais de 1s num emulador, ainda
  /// mais na primeira vez). Por isso esperamos ele aparecer antes de contar
  /// o tempo de exibição — em vez de confiar num delay fixo que pode disparar
  /// cedo demais.
  Future<void> _waitLoadThenSchedule() async {
    while (mounted && _icon.viewModelInstance == null) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    if (!mounted) return;
    await Future.delayed(widget.playDuration);
    if (mounted) {
      _icon.viewModelInstance?.boolean('active')?.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RiveIconWidget(
      widget: RiveAnimatedIcon(
        riveIcon: widget.riveIcon,
        width: widget.width,
        height: widget.height,
        color: widget.color,
        strokeWidth: widget.strokeWidth,
        loopAnimation: true, // liga o "active" assim que o .riv carrega
      ),
      icon: _icon,
    );
  }
}
