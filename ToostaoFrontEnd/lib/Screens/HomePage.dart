import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';
import '../Services/FinanceData.dart';
import '../Services/FotoPerfil.dart';
import '../Services/UserSession.dart';
import 'ConnectBankScreen.dart';
import 'TransactionsPage.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../Widgets/AutoPlayRiveIcon.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _nomeUsuario;

  FinanceSnapshot? _dados;
  bool carregando = true;
  double saldoTotal = 0;
  double gastosHoje = 0;

  @override
  void initState() {
    super.initState();
    FinanceData.versao.addListener(_aoInvalidar);
    _carregarNomeUsuario();
    FotoPerfil.carregar();
    carregarDados();
  }

  @override
  void dispose() {
    FinanceData.versao.removeListener(_aoInvalidar);
    super.dispose();
  }

  void _aoInvalidar() => carregarDados();

  Future<void> _carregarNomeUsuario() async {
    final nome = await UserSession.nomeDeUsuario();
    if (mounted) {
      setState(() {
        _nomeUsuario = nome.isNotEmpty ? nome : null;
      });
    }
  }

  Future<void> carregarDados({bool forcar = false}) async {
    if (!mounted) return;

    if (_dados == null) {
      setState(() {
        carregando = true;
      });
    }

    try {
      final dados = await FinanceData.carregar(forcar: forcar);

      var saldo = 0.0;
      for (final conta in dados.contas) {
        saldo += FinanceSnapshot.numero(conta['balance']);
      }

      final gastos = dados.gastosDoDia(DateTime.now());

      if (!mounted) return;
      setState(() {
        _dados = dados;
        saldoTotal = saldo;
        gastosHoje = gastos;
      });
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
  }

  Widget _iconePadraoBanco() {
    return Icon(
      Icons.account_balance_wallet_outlined,
      color: ColorWhite,
      size: 24,
    );
  }

  Widget _logoDoBanco(String? itemId) {
    if (itemId == null) {
      return _iconePadraoBanco();
    }

    final dados = _dados;
    if (dados == null) {
      return _iconePadraoBanco();
    }

    final banco = dados.bancosPorItem[itemId];
    if (banco == null) {
      return _iconePadraoBanco();
    }

    final logo = banco['logoUrl'];
    final logoUrl = logo is String ? logo.trim() : '';

    if (logoUrl.isEmpty) {
      return _iconePadraoBanco();
    }

    if (logoUrl.toLowerCase().contains('.svg')) {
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
      );
    }

    return Image.network(
      logoUrl,
      width: 24,
      height: 24,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const SizedBox(
          width: 24,
          height: 24,
          child: Center(
            child: SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _iconePadraoBanco(),
    );
  }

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
    final contas = _dados?.contas ?? const <Map<String, dynamic>>[];
    final nomeBanco = _dados?.nomeBancoSelecionado;

    return Scaffold(
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: carregando && _dados == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: () => carregarDados(forcar: true),
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    SizedBox(
                      height: (MediaQuery.sizeOf(context).height * 0.045).clamp(
                        18.0,
                        36.0,
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Column(
                          children: [
                            _buildAvatar(),
                            const SizedBox(height: 14),
                            Text(
                              _nomeUsuario != null
                                  ? 'Seja bem-vindo, $_nomeUsuario!'
                                  : 'Seja bem-vindo!',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: ColorWhite,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (nomeBanco != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                'Mostrando apenas: $nomeBanco',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.poppins(
                                  color: ColorWhite.withOpacity(0.7),
                                  fontSize: 12,
                                ),
                              ),
                            ],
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

                    Row(
                      children: [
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