import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Widgets/GlassCard.dart';
import '../Models/CardModel.dart';
import 'NewCardScreen.dart';
import 'SubscriptionsScreen.dart';

class IncomeScreen extends StatefulWidget {
  const IncomeScreen({super.key});

  @override
  State<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends State<IncomeScreen> {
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

  Future<void> _adicionarCartao() async {
    final novo = await Navigator.push<CardModel>(
      context,
      MaterialPageRoute(builder: (_) => const NewCardScreen()),
    );

    if (novo != null) {
      setState(() => _cartoes.add(novo));
      // desliza até o cartão recém-adicionado
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            _cartoes.length - 1,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
          );
        }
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
          _buildTabs(),
          const SizedBox(height: 14),
          _buildSearch(),
          const SizedBox(height: 16),
          _buildCarrossel(),
          const SizedBox(height: 16),
          _buildBotaoAdicionar(),
          const SizedBox(height: 16),
          _cartoes.isNotEmpty
              ? _buildResumoCard(_cartoes[_currentPage])
              : _buildResumoVazio(),
          const SizedBox(height: 30),
        ],
      ),
    );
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
      return GestureDetector(
        onTap: _adicionarCartao,
        child: SizedBox(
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
                  Text(
                    'Toque para adicionar',
                    style: GoogleFonts.poppins(
                      color: ColorWhite.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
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

  // ---------- Botão adicionar cartão ----------
  Widget _buildBotaoAdicionar() {
    return GestureDetector(
      onTap: _adicionarCartao,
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
              'Adicionar cartão',
              style: GoogleFonts.poppins(
                color: ColorWhite,
                fontSize: 13,
                fontWeight: FontWeight.w600,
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