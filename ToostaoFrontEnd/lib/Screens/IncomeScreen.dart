import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Services/PluggyServicesDART.dart';
import '../Widgets/GlassCard.dart';
import '../Models/CardModel.dart';
import 'SubscriptionsScreen.dart';
import '../Widgets/PopupAnimado.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
  final PluggyService pluggyService = PluggyService();
  final PageController _pageController = PageController(viewportFraction: 0.9);
  final TextEditingController _searchController = TextEditingController();
  int _currentPage = 0;
  int _selectedTab = 0;

  static const _tabs = ['Parcelamentos', 'Assinaturas', 'Transações'];
  static const _meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  ];

  final List<CardModel> _cartoes = [];

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _moeda(double v) => 'R\$ ${v.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorGreblu,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 12),
          _buildTabs(),
          const SizedBox(height: 14),
          _buildBotoesAtalho(),
          const SizedBox(height: 14),
          // a aba Assinaturas já tem o próprio filtro, então esconde a busca
          if (_selectedTab != 1) ...[
            _buildSearch(),
            const SizedBox(height: 16),
          ],
          if (_selectedTab == 0)
            ..._buildParcelamentos()
          else if (_selectedTab == 1)
            const SubscriptionsScreen()
          else
            _buildEmBreve('Transações'),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // conteúdo da aba Parcelamentos
  List<Widget> _buildParcelamentos() {
    return [
      _buildCarrossel(),
      const SizedBox(height: 16),
      _cartoes.isNotEmpty
          ? _buildResumoCard(_cartoes[_currentPage])
          : _buildResumoVazio(),
    ];
  }

  // placeholder para a aba que ainda não existe
  Widget _buildEmBreve(String titulo) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: Center(
          child: Text(
            '$titulo em breve',
            style: GoogleFonts.poppins(
              color: ColorWhite.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  // ---------- Botões de atalho (Meus limites / Entradas do mês) ----------
  Widget _buildBotoesAtalho() {
    return Row(
      children: [
        Expanded(
          child: _botaoAcao(
            icone: Icons.speed_outlined,
            texto: 'Meus limites',
            onTap: _abrirMeusLimites,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _botaoAcao(
            icone: Icons.trending_up_outlined,
            texto: 'Entradas do mês',
            onTap: _abrirEntradasDoMes,
          ),
        ),
      ],
    );
  }

  Widget _botaoAcao({
    required IconData icone,
    required String texto,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: ColorWhite.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ColorWhite.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 18, color: ColorWhite),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                texto,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

 // ---------- Meus limites ----------
Future<void> _abrirMeusLimites() async {
  mostrarPopupAnimado(
    context: context,
    builder: (dialogContext) {
      return FutureBuilder<List<dynamic>>(
        future: pluggyService.buscarContas(),
        builder: (context, snapshot) {
          final contasCredito = (snapshot.data ?? [])
              .where((c) => c['type'] == 'CREDIT' && c['creditData'] != null)
              .toList();

          return PopupBranco(
            titulo: 'Meus limites',
            children: [
              if (snapshot.connectionState == ConnectionState.waiting)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(color: ColorGreblu),
                  ),
                )
              else if (contasCredito.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Nenhum cartão de crédito conectado ainda.',
                    style: estiloTextoPopup,
                  ),
                )
              else
                ...contasCredito.map((conta) {
                  final credito = conta['creditData'] ?? {};
                  final limite = (credito['creditLimit'] ?? 0).toDouble();
                  final disponivel =
                      (credito['availableCreditLimit'] ?? 0).toDouble();
                  final usado = limite - disponivel;
                  final percentualUsado =
                      limite > 0 ? (usado / limite).clamp(0.0, 1.0) : 0.0;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: CaixaPopup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            conta['name'] ?? 'Cartão',
                            style: estiloTextoPopup
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: percentualUsado,
                              minHeight: 6,
                              backgroundColor:
                                  ColorGreblu.withValues(alpha: 0.2),
                              color: ColorGreblu,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Usado: R\$ ${usado.toStringAsFixed(2)}  •  Disponível: R\$ ${disponivel.toStringAsFixed(2)}',
                            style: estiloTextoPopup,
                          ),
                          Text(
                            'Limite total: R\$ ${limite.toStringAsFixed(2)}',
                            style: estiloTextoPopup,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      );
    },
  );
}

  // ---------- Entradas do mês ----------
Future<void> _abrirEntradasDoMes() async {
  mostrarPopupAnimado(
    context: context,
    builder: (dialogContext) {
      return FutureBuilder<double>(
        future: _calcularEntradasDoMes(),
        builder: (context, snapshot) {
          return PopupBranco(
            titulo: 'Entradas do mês',
            children: [
              Text(
                'Soma de todas as transações de crédito (entradas) do mês atual, em todas as contas conectadas.',
                style: estiloTextoPopup.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 16),
              if (snapshot.connectionState == ConnectionState.waiting)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: CircularProgressIndicator(color: ColorGreblu),
                  ),
                )
              else
                CaixaPopup(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total no mês', style: estiloTextoPopup),
                      Text(
                        'R\$ ${(snapshot.data ?? 0).toStringAsFixed(2)}',
                        style: estiloTextoPopup
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      );
    },
  );
}

  Future<double> _calcularEntradasDoMes() async {
    double total = 0;
    final hoje = DateTime.now();

    try {
      final contas = await pluggyService.buscarContas();

      for (final conta in contas) {
        final accountId = conta['id'].toString();
        final transacoes = await pluggyService.buscarTransacoes(accountId);

        for (final t in transacoes) {
          final dataStr = t['date'];
          final valor = (t['amount'] ?? 0).toDouble();

          if (dataStr == null || valor <= 0) continue;

          try {
            final data = DateTime.parse(dataStr);
            if (data.year == hoje.year && data.month == hoje.month) {
              total += valor;
            }
          } catch (_) {
            // data em formato inesperado, ignora essa transação
          }
        }
      }
    } catch (e) {
      debugPrint('Erro ao calcular entradas do mês: $e');
    }

    return total;
  }

  // ---------- Abas ----------
  Widget _buildTabs() {
    return Row(
      children: List.generate(_tabs.length, (i) {
        final selected = _selectedTab == i;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedTab = i),
            child: Container(
              margin: EdgeInsets.only(right: i == _tabs.length - 1 ? 0 : 8),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: ColorWhite.withOpacity(selected ? 0.25 : 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ColorWhite.withOpacity(selected ? 0.6 : 0.25),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _tabs[i],
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // ---------- Busca + filtro ----------
  Widget _buildSearch() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Buscar parcelas',
              hintStyle: GoogleFonts.poppins(
                color: ColorWhite.withOpacity(0.6),
                fontSize: 13,
              ),
              prefixIcon: Icon(Icons.search, color: ColorWhite.withOpacity(0.8)),
              isDense: true,
              filled: true,
              fillColor: ColorWhite.withOpacity(0.12),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: ColorWhite.withOpacity(0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: ColorWhite.withOpacity(0.7)),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: Icon(Icons.filter_alt_outlined, color: ColorWhite),
          onPressed: () {
            // TODO: abrir filtros
          },
        ),
      ],
    );
  }

  // ---------- Carrossel de cartões ----------
  Widget _buildCarrossel() {
    if (_cartoes.isEmpty) {
      return SizedBox(
        height: 170,
        child: GlassCard(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.credit_card_outlined,
                    size: 36, color: ColorWhite.withOpacity(0.7)),
                const SizedBox(height: 8),
                Text(
                  'Nenhum cartão cadastrado',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _cartoes.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _buildCartaoItem(_cartoes[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_cartoes.length, (i) {
            final ativo = i == _currentPage;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: ativo ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: ColorWhite.withOpacity(ativo ? 0.9 : 0.35),
                borderRadius: BorderRadius.circular(4),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCartaoItem(CardModel c) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              c.tipo == 'Crédito' ? 'Débito / Crédito' : 'Débito',
              style: GoogleFonts.poppins(
                color: ColorWhite,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${c.nome} •••• ${c.final4}',
              style: GoogleFonts.poppins(
                color: ColorWhite.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Ano ${c.ano}',
              style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                c.faturaFechada ? 'Fatura fechada' : 'Fatura aberta',
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Resumo do cartão selecionado ----------
  Widget _buildResumoCard(CardModel c) {
    final hoje = DateTime.now();
    final esteMes = DateTime(hoje.year, hoje.month, c.diaVencimento);
    final proximo = esteMes.isBefore(DateTime(hoje.year, hoje.month, hoje.day))
        ? DateTime(hoje.year, hoje.month + 1, c.diaVencimento)
        : esteMes;
    final pct = c.limite == 0 ? 0.0 : (c.utilizado / c.limite).clamp(0.0, 1.0);

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                c.nome,
                style: GoogleFonts.poppins(
                  color: ColorWhite.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
              Text(
                '${_meses[hoje.month - 1]} - ${hoje.year}',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Limite',
                style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
              ),
              Text(
                _moeda(c.limite),
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: ColorWhite.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(ColorWhite),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildValorLabel(_moeda(c.utilizado), 'Utilizado',
                  CrossAxisAlignment.start),
              _buildValorLabel(_moeda(c.disponivel), 'Disponível',
                  CrossAxisAlignment.end),
            ],
          ),
          Divider(height: 28, color: ColorWhite.withOpacity(0.2)),
          Center(
            child: Column(
              children: [
                Text(
                  'Próximo vencimento',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${proximo.day} de ${_meses[proximo.month - 1]}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Resumo vazio (sem cartões cadastrados) ----------
  Widget _buildResumoVazio() {
    final hoje = DateTime.now();

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '—',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
              Text(
                '${_meses[hoje.month - 1]} - ${hoje.year}',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Limite',
                style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
              ),
              Text(
                'R\$ 0.00',
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: 0,
              minHeight: 6,
              backgroundColor: ColorWhite.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(ColorWhite),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildValorLabel('R\$ 0.00', 'Utilizado', CrossAxisAlignment.start),
              _buildValorLabel('R\$ 0.00', 'Disponível', CrossAxisAlignment.end),
            ],
          ),
          Divider(height: 28, color: ColorWhite.withOpacity(0.2)),
          Center(
            child: Column(
              children: [
                Text(
                  'Próximo vencimento',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '—',
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildValorLabel(
      String valor, String label, CrossAxisAlignment alinhamento) {
    return Column(
      crossAxisAlignment: alinhamento,
      children: [
        Text(
          valor,
          style: GoogleFonts.poppins(
            color: ColorWhite,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            color: ColorWhite.withOpacity(0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}