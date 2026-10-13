import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Models/CardModel.dart';
import '../Services/FinanceData.dart';
import '../Widgets/GlassCard.dart';
import 'NewCardScreen.dart';
import 'SubscriptionsScreen.dart';

/// TELA "ANÁLISE DE RENDA"
///
/// Dados:
///  - Cartões, parcelamentos, assinaturas e transações: vêm da Pluggy
///    (FinanceData), automaticamente.
///  - Cartões cadastrados à mão (NewCardScreen): ficam só nesta sessão,
///    ainda não existe endpoint para guardá-los no banco.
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

  FinanceSnapshot? _dados;
  bool _carregando = true;
  bool _erro = false;

  // Cartões cadastrados manualmente (CardModel devolvido pela NewCardScreen).
  final List<CardModel> _cartoesManuais = [];

  static const _tabs = ['Parcelamentos', 'Assinaturas', 'Transações'];
  static const _hints = ['Buscar parcelas', 'Buscar assinaturas', 'Buscar transações'];
  static const _meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  ];

  List<CardModel> get _cartoes =>
      [...(_dados?.cartoes ?? const <CardModel>[]), ..._cartoesManuais];

  @override
  void initState() {
    super.initState();
    FinanceData.versao.addListener(_aoInvalidar);
    _carregar();
  }

  // A bank was connected/disconnected: fetch everything again.
  void _aoInvalidar() => _carregar(forcar: true);

  @override
  void dispose() {
    FinanceData.versao.removeListener(_aoInvalidar);
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _carregar({bool forcar = false}) async {
    if (mounted) {
      setState(() {
        _carregando = true;
        _erro = false;
      });
    }

    try {
      final dados = await FinanceData.carregar(forcar: forcar);
      if (!mounted) return;
      setState(() {
        _dados = dados;
        _carregando = false;
      });
    } catch (e) {
      debugPrint('Erro ao carregar a análise de renda: $e');
      if (!mounted) return;
      setState(() {
        _erro = true;
        _carregando = false;
      });
    }
  }

  String _moeda(num v) => 'R\$ ${v.toStringAsFixed(2)}';

  String _data(dynamic v) {
    final d = v is DateTime ? v : DateTime.tryParse('$v');
    if (d == null) return '--/--/----';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _adicionarCartao() async {
    final novo = await Navigator.push<CardModel>(
      context,
      MaterialPageRoute(builder: (_) => const NewCardScreen()),
    );

    if (novo != null) {
      setState(() => _cartoesManuais.add(novo));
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

  bool _combina(String busca, List<dynamic> campos) {
    if (busca.isEmpty) return true;
    return campos.any((c) => '$c'.toLowerCase().contains(busca));
  }

  @override
  Widget build(BuildContext context) {
    final cartoes = _cartoes;
    final indice = cartoes.isEmpty
        ? 0
        : (_currentPage < cartoes.length ? _currentPage : cartoes.length - 1);

    return Container(
      color: ColorGreblu,
      child: RefreshIndicator(
        onRefresh: () => _carregar(forcar: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 12),
            _buildTabs(),
            const SizedBox(height: 14),
            _buildSearch(),
            const SizedBox(height: 16),
            _buildCarrossel(cartoes),
            const SizedBox(height: 16),
            _buildBotaoAdicionar(),
            const SizedBox(height: 16),
            cartoes.isNotEmpty
                ? _buildResumoCard(cartoes[indice])
                : _buildResumoVazio(),
            const SizedBox(height: 20),
            _buildConteudoAba(),
            const SizedBox(height: 30),
          ],
        ),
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
                color: ColorWhite.withValues(alpha: selected ? 0.25 : 0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ColorWhite.withValues(alpha: selected ? 0.6 : 0.25),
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
            onChanged: (_) => setState(() {}),
            style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
            decoration: InputDecoration(
              hintText: _hints[_selectedTab],
              hintStyle: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.6),
                fontSize: 13,
              ),
              prefixIcon:
                  Icon(Icons.search, color: ColorWhite.withValues(alpha: 0.8)),
              isDense: true,
              filled: true,
              fillColor: ColorWhite.withValues(alpha: 0.12),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: ColorWhite.withValues(alpha: 0.3)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: ColorWhite.withValues(alpha: 0.7)),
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
  Widget _buildCarrossel(List<CardModel> cartoes) {
    if (_carregando && _dados == null) {
      return const SizedBox(
        height: 170,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (cartoes.isEmpty) {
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
                      size: 36, color: ColorWhite.withValues(alpha: 0.7)),
                  const SizedBox(height: 8),
                  Text(
                    _erro ? 'Não foi possível carregar' : 'Nenhum cartão cadastrado',
                    style: GoogleFonts.poppins(
                      color: ColorWhite.withValues(alpha: 0.8),
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    _erro ? 'Puxe para baixo para tentar de novo' : 'Toque para adicionar',
                    style: GoogleFonts.poppins(
                      color: ColorWhite.withValues(alpha: 0.5),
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

    final ativoAtual =
        _currentPage < cartoes.length ? _currentPage : cartoes.length - 1;

    return Column(
      children: [
        SizedBox(
          height: 170,
          child: PageView.builder(
            controller: _pageController,
            itemCount: cartoes.length,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _buildCartaoItem(cartoes[i]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(cartoes.length, (i) {
            final ativo = i == ativoAtual;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: ativo ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: ColorWhite.withValues(alpha: ativo ? 0.9 : 0.35),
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.7),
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
          border: Border.all(color: ColorWhite.withValues(alpha: 0.3)),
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
              Expanded(
                child: Text(
                  c.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '${_meses[hoje.month - 1]} - ${hoje.year}',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withValues(alpha: 0.7),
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
              backgroundColor: ColorWhite.withValues(alpha: 0.2),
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
          Divider(height: 28, color: ColorWhite.withValues(alpha: 0.2)),
          Center(
            child: Column(
              children: [
                Text(
                  'Próximo vencimento',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.7),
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
                  color: ColorWhite.withValues(alpha: 0.7),
                  fontSize: 13,
                ),
              ),
              Text(
                '${_meses[hoje.month - 1]} - ${hoje.year}',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withValues(alpha: 0.7),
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
              backgroundColor: ColorWhite.withValues(alpha: 0.2),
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
          Divider(height: 28, color: ColorWhite.withValues(alpha: 0.2)),
          Center(
            child: Column(
              children: [
                Text(
                  'Próximo vencimento',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.7),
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
            color: ColorWhite.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ---------- Conteúdo da aba selecionada ----------
  Widget _buildConteudoAba() {
    final dados = _dados;

    if (dados == null) {
      return _vazio(_carregando ? 'Carregando...' : 'Sem dados para mostrar.');
    }
    if (dados.contas.isEmpty) {
      return _vazio('Conecte um banco na tela inicial para ver seus dados.');
    }

    final busca = _searchController.text.trim().toLowerCase();

    switch (_selectedTab) {
      case 0:
        return _buildParcelamentos(
          dados.parcelamentos
              .where((p) => _combina(busca, [p['nome'], p['conta']]))
              .toList(),
        );
      case 1:
        return Column(
          children: [
            SubscriptionsTab(
              assinaturas: dados.assinaturas
                  .where((a) => _combina(busca, [a['nome'], a['conta']]))
                  .toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Estimativa: gastos com a mesma descrição e valor parecido em meses diferentes.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.55),
                fontSize: 11,
              ),
            ),
          ],
        );
      default:
        return _buildTransacoes(
          dados.todasTransacoes
              .where((t) => _combina(busca, [t['description'], t['_conta']]))
              .take(40)
              .toList(),
        );
    }
  }

  Widget _vazio(String texto) {
    return GlassCard(
      child: SizedBox(
        width: double.infinity,
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            color: ColorWhite.withValues(alpha: 0.7),
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildParcelamentos(List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) return _vazio('Nenhum parcelamento encontrado.');

    final restanteTotal =
        lista.fold<double>(0, (s, p) => s + (p['restante'] as double));

    return Column(
      children: [
        GlassCard(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total a pagar nas próximas parcelas',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _moeda(restanteTotal),
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...lista.map((p) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${p['nome']}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.poppins(
                            color: ColorWhite,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'Parcela ${p['parcelaAtual']} de ${p['totalParcelas']} • ${p['conta']}',
                          style: GoogleFonts.poppins(
                            color: ColorWhite.withValues(alpha: 0.6),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _moeda(p['valorParcela'] as double),
                        style: GoogleFonts.poppins(
                          color: ColorWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Restam ${_moeda(p['restante'] as double)}',
                        style: GoogleFonts.poppins(
                          color: ColorWhite.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTransacoes(List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) return _vazio('Nenhuma transação encontrada.');

    return Column(
      children: lista.map((t) {
        final despesa = FinanceSnapshot.ehDespesa(t);
        final valor = FinanceSnapshot.numero(t['amount']).abs();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  despesa ? Icons.arrow_upward : Icons.arrow_downward,
                  color: ColorWhite,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${t['description'] ?? 'Transação'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: ColorWhite,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${_data(t['date'])} • ${t['_conta']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          color: ColorWhite.withValues(alpha: 0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${despesa ? '-' : '+'}${_moeda(valor)}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
