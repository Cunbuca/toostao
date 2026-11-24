import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Services/PluggyServicesDART.dart';
import '../Services/FotoPerfil.dart';
import 'ConnectBankScreen.dart';
import 'TransactionsPage.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Widgets/AutoPlayRiveIcon.dart';

/// HOME PAGE
/// Saudação com avatar + nome de quem está logado, cards em efeito
/// vidro fosco e carrossel que gira sozinho mas é arrastável, com os
/// dados vindos de verdade da Pluggy (saldo, gastos de hoje, contas).
///
/// O avatar mostra a foto de perfil (FotoPerfil) e pode ser tocado
/// para trocar a foto direto daqui.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PluggyService pluggyService = PluggyService();

  String? _nomeUsuario;

  bool carregando = true;
  List contas = [];
  double saldoTotal = 0;
  double gastosHoje = 0;
  Map<String, String?> _logosPorItemId = {};

  @override
  void initState() {
    super.initState();
    _carregarNomeUsuario();
    FotoPerfil.carregar();
    carregarDados();
  }

  Future<void> _carregarNomeUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final nome = prefs.getString('usuario');
    if (mounted) {
      setState(() {
        _nomeUsuario = nome;
      });
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> carregarDados() async {
    if (!mounted) return;

    setState(() {
      carregando = true;
    });

    try {
      final resultado = await pluggyService.buscarContas();
      final bancos = await pluggyService.buscarBancosVinculados();

      final novoMapaLogos = <String, String?>{};
      for (final banco in bancos) {
        final itemId = banco['itemId']?.toString();
        if (itemId != null) {
          novoMapaLogos[itemId] = banco['logoUrl']?.toString();
        }
      }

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
          _logosPorItemId = novoMapaLogos;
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

  Widget _logoDoBanco(String? itemId) {
    final logoUrl = itemId != null ? _logosPorItemId[itemId] : null;

    if (logoUrl == null || logoUrl.isEmpty) {
      return const Icon(
        Icons.account_balance_wallet_outlined,
        color: ColorWhite,
        size: 24,
      );
    }

    return SvgPicture.network(
      logoUrl,
      width: 24,
      height: 24,
      placeholderBuilder: (context) => const SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      errorBuilder: (context, error, stackTrace) => const Icon(
        Icons.account_balance_wallet_outlined,
        color: ColorWhite,
        size: 24,
      ),
    );
  }

  /// Avatar com a foto de perfil. Toque = escolher outra foto da galeria.
  Widget _buildAvatar() {
    return ValueListenableBuilder<Uint8List?>(
      valueListenable: FotoPerfil.notifier,
      builder: (context, foto, _) {
        return GestureDetector(
          onTap: FotoPerfil.escolher,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: ColorWhite.withOpacity(0.15),
                backgroundImage: foto != null ? MemoryImage(foto) : null,
                child: foto == null
                    ? Icon(Icons.person, color: ColorWhite, size: 40)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: ColorWhite,
                    shape: BoxShape.circle,
                    border: Border.all(color: ColorGreblu, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 14,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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

                    // SAUDAÇÃO — foto de perfil (toque para trocar) + nome
                    // de quem está logado, centralizado e grande
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            _buildAvatar(),
                            const SizedBox(height: 14),
                            Text(
                              _nomeUsuario != null
                                  ? 'Seja bem-vindo!, $_nomeUsuario'
                                  : 'Seja bem-vindo!',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: ColorWhite,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Saldo total',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          color: ColorWhite.withOpacity(0.6),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: AutoPlayRiveIcon(
                                        riveIcon: RiveIcon.graph,
                                        width: 32,
                                        height: 32,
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
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Gastos de Hoje',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          color: ColorWhite.withOpacity(0.6),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const SizedBox(
                                      width: 32,
                                      height: 32,
                                      child: AutoPlayRiveIcon(
                                        riveIcon: RiveIcon.card,
                                        width: 32,
                                        height: 32,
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
                                    child: _logoDoBanco(
                                        conta['itemId']?.toString()),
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