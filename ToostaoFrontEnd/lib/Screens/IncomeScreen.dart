import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Services/FinanceData.dart';
import '../Widgets/GlassCard.dart';
import '../Widgets/PopupAnimado.dart';

final RegExp _regexParcela = RegExp(r'(\d{1,2})\s*/\s*(\d{1,2})\s*$');

final RegExp _regexNaoAssinatura = RegExp(
  r'\b(PIX|TED|DOC|TRANSFER[EÊ]NCIA|PAGAMENTO REALIZADO|PAGAMENTO RECEBIDO|APORTE|RESGATE|COFRINHO|SAQUE|DEP[OÓ]SITO|BOLETO|TARIFA|IOF|JUROS|ESTORNO|RENDIMENTO)\b',
);

const int _minMesesAssinatura = 3;
const int _toleranciaDiasAssinatura = 5;

double _numero(dynamic valor) {
  if (valor is num) return valor.toDouble();
  return double.tryParse(valor?.toString() ?? '') ?? 0.0;
}

String _chave(String texto) =>
    texto.toUpperCase().replaceAll(RegExp(r'\s+'), ' ').trim();

String _dataBr(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

String _final4(dynamic numero) {
  final digitos = (numero?.toString() ?? '').replaceAll(RegExp(r'\D'), '');
  if (digitos.isEmpty) return '';
  return digitos.length <= 4 ? digitos : digitos.substring(digitos.length - 4);
}

Map<String, dynamic> _mapa(dynamic valor) =>
    valor is Map ? Map<String, dynamic>.from(valor) : <String, dynamic>{};

DateTime? _dataIso(dynamic valor) =>
    DateTime.tryParse(valor?.toString() ?? '')?.toUtc();

int _indiceMes(DateTime d) => d.year * 12 + d.month;

class _Transacao {
  final String contaId;
  final String contaNome;
  final String descricao;
  final String operacao;
  final DateTime data;
  final double valor;
  final int? parcelaAtual;
  final int? totalParcelas;

  const _Transacao({
    required this.contaId,
    required this.contaNome,
    required this.descricao,
    required this.operacao,
    required this.data,
    required this.valor,
    this.parcelaAtual,
    this.totalParcelas,
  });
}

class _Assinatura {
  final String nome;
  final String contaNome;
  final double valor;
  final DateTime ultima;
  final int cobrancas;
  final bool ativa;

  const _Assinatura({
    required this.nome,
    required this.contaNome,
    required this.valor,
    required this.ultima,
    required this.cobrancas,
    required this.ativa,
  });
}

bool _ehMovimentacaoComum(_Transacao t) {
  if (_regexNaoAssinatura.hasMatch(_chave(t.descricao))) return true;
  final op = t.operacao.toUpperCase();
  return op.contains('PIX') ||
      op.contains('TED') ||
      op.contains('DOC') ||
      op.contains('TRANSFER') ||
      op.contains('BOLETO');
}

_Transacao? _lerTransacao(dynamic bruto, Map<String, dynamic> conta) {
  if (bruto is! Map) return null;
  final data = _dataIso(bruto['date']);
  if (data == null) return null;

  var descricao =
      (bruto['description'] ?? bruto['descriptionRaw'] ?? '').toString().trim();
  int? atual;
  int? total;

  final meta = bruto['creditCardMetadata'];
  if (meta is Map) {
    atual = int.tryParse(meta['installmentNumber']?.toString() ?? '');
    total = int.tryParse(meta['totalInstallments']?.toString() ?? '');
  }

  if ((atual == null || total == null) && conta['type'] == 'CREDIT') {
    final m = _regexParcela.firstMatch(descricao);
    if (m != null) {
      final a = int.parse(m.group(1)!);
      final b = int.parse(m.group(2)!);
      if (b >= 2 && b <= 48 && a >= 1 && a <= b) {
        atual = a;
        total = b;
        descricao = descricao.replaceRange(m.start, m.end, '').trim();
      }
    }
  }

  if (atual == null || total == null || total < 2) {
    atual = null;
    total = null;
  }

  return _Transacao(
    contaId: conta['id'].toString(),
    contaNome: (conta['name'] ?? 'Conta').toString(),
    descricao: descricao.isEmpty ? 'Transação' : descricao,
    operacao: (bruto['operationType'] ?? '').toString(),
    data: data,
    valor: _numero(bruto['amount']),
    parcelaAtual: atual,
    totalParcelas: total,
  );
}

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
  int _limiteTransacoes = 30;
  String? _contaFiltro;
  String? _nomeBanco;

  bool _carregando = true;
  bool _erro = false;
  List<Map<String, dynamic>> _contas = [];
  List<_Transacao> _transacoes = [];
  late Future<void> _carga;

  static const _tabs = ['Parcelamentos', 'Assinaturas', 'Transações'];
  static const _meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro'
  ];

  @override
  void initState() {
    super.initState();
    FinanceData.versao.addListener(_aoInvalidar);
    _searchController.addListener(() {
      if (mounted) setState(() => _limiteTransacoes = 30);
    });
    _carga = _executarCarga();
  }

  @override
  void dispose() {
    FinanceData.versao.removeListener(_aoInvalidar);
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _aoInvalidar() {
    if (!mounted) return;
    _carga = _executarCarga();
  }

  Future<void> _executarCarga({bool forcar = false}) async {
    try {
      final dados = await FinanceData.carregar(forcar: forcar);
      final contas =
          dados.contas.map((c) => Map<String, dynamic>.from(c)).toList();

      final todas = <_Transacao>[];
      for (final conta in contas) {
        final brutas = dados.transacoesPorConta['${conta['id']}'] ??
            const <Map<String, dynamic>>[];
        for (final t in brutas) {
          final lida = _lerTransacao(t, conta);
          if (lida != null) todas.add(lida);
        }
      }
      todas.sort((a, b) => b.data.compareTo(a.data));

      if (!mounted) return;

      final totalCartoes = contas.where((c) => c['type'] == 'CREDIT').length;
      var resetouPagina = false;
      if (_currentPage >= totalCartoes) {
        _currentPage = 0;
        resetouPagina = true;
      }

      setState(() {
        _contas = contas;
        _transacoes = todas;
        _nomeBanco = dados.nomeBancoSelecionado;
        _carregando = false;
        _erro = false;
        if (_contaFiltro != null &&
            !contas.any((c) => c['id'].toString() == _contaFiltro)) {
          _contaFiltro = null;
        }
      });

      if (resetouPagina && _pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    } catch (e) {
      debugPrint('Erro ao carregar a análise de renda: $e');
      if (!mounted) return;
      setState(() {
        _carregando = false;
        _erro = true;
      });
    }
  }

  Future<void> _recarregar() {
    setState(() {
      _carregando = true;
      _erro = false;
    });
    _carga = _executarCarga(forcar: true);
    return _carga;
  }

  List<Map<String, dynamic>> get _cartoes =>
      _contas.where((c) => c['type'] == 'CREDIT').toList();

  String _moeda(double v) => 'R\$ ${v.toStringAsFixed(2)}';

  double _entradasDoMes() {
    final hoje = DateTime.now();
    return _transacoes
        .where((t) =>
            t.valor > 0 && t.data.year == hoje.year && t.data.month == hoje.month)
        .fold(0.0, (soma, t) => soma + t.valor);
  }

  List<_Transacao> _parcelamentos() {
    final grupos = <String, _Transacao>{};
    for (final t in _transacoes) {
      if (t.parcelaAtual == null || t.totalParcelas == null) continue;
      final chave = '${t.contaId}|${_chave(t.descricao)}|${t.totalParcelas}';
      final existente = grupos[chave];
      if (existente == null || t.parcelaAtual! > existente.parcelaAtual!) {
        grupos[chave] = t;
      }
    }
    final lista = grupos.values.toList()
      ..sort((a, b) => b.data.compareTo(a.data));
    return lista;
  }

  List<_Assinatura> _assinaturas() {
    final grupos = <String, List<_Transacao>>{};
    for (final t in _transacoes) {
      if (t.valor >= 0 || t.totalParcelas != null) continue;
      if (_ehMovimentacaoComum(t)) continue;
      if (_contaFiltro != null && t.contaId != _contaFiltro) continue;
      grupos
          .putIfAbsent('${t.contaId}|${_chave(t.descricao)}', () => [])
          .add(t);
    }

    final hoje = DateTime.now();
    final resultado = <_Assinatura>[];

    for (final lista in grupos.values) {
      lista.sort((a, b) => b.data.compareTo(a.data));
      final ultima = lista.first;
      final valor = ultima.valor.abs();

      final parecidas = lista
          .where((t) => (t.valor.abs() - valor).abs() <= valor * 0.05)
          .toList();

      final porMes = <int, _Transacao>{};
      var repetiuNoMes = false;
      for (final t in parecidas) {
        final mes = _indiceMes(t.data);
        if (porMes.containsKey(mes)) {
          repetiuNoMes = true;
          break;
        }
        porMes[mes] = t;
      }
      if (repetiuNoMes) continue;

      final mesUltima = _indiceMes(ultima.data);
      var sequencia = 0;
      while (true) {
        final cobranca = porMes[mesUltima - sequencia];
        if (cobranca == null) break;
        if ((cobranca.data.day - ultima.data.day).abs() >
            _toleranciaDiasAssinatura) {
          break;
        }
        sequencia++;
      }
      if (sequencia < _minMesesAssinatura) continue;

      resultado.add(_Assinatura(
        nome: ultima.descricao,
        contaNome: ultima.contaNome,
        valor: valor,
        ultima: ultima.data,
        cobrancas: sequencia,
        ativa: hoje.difference(ultima.data).inDays <= 40,
      ));
    }

    resultado.sort((a, b) {
      if (a.ativa != b.ativa) return a.ativa ? -1 : 1;
      return b.valor.compareTo(a.valor);
    });
    return resultado;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorGreblu,
      child: RefreshIndicator(
        onRefresh: _recarregar,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 12),
            if (_nomeBanco != null) ...[
              Text(
                'Mostrando apenas: $_nomeBanco',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 10),
            ],
            _buildTabs(),
            const SizedBox(height: 14),
            _buildBotoesAtalho(),
            const SizedBox(height: 14),
            if (_selectedTab != 1) ...[
              _buildSearch(),
              const SizedBox(height: 16),
            ],
            if (_carregando)
              const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_erro)
              _buildErro()
            else if (_selectedTab == 0)
              ..._buildParcelamentos()
            else if (_selectedTab == 1)
              ..._buildAssinaturas()
            else
              _buildTransacoes(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildErro() {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              'Não foi possível carregar seus dados.',
              style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
            ),
            TextButton(
              onPressed: _recarregar,
              child: Text(
                'Tentar de novo',
                style: GoogleFonts.poppins(color: ColorWhite),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVazio(IconData icone, String texto) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 40, color: ColorWhite.withValues(alpha: 0.7)),
            const SizedBox(height: 10),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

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
          color: ColorWhite.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ColorWhite.withValues(alpha: 0.3)),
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

  Future<void> _abrirMeusLimites() async {
    mostrarPopupAnimado(
      context: context,
      builder: (dialogContext) {
        return FutureBuilder<void>(
          future: _carga,
          builder: (context, snapshot) {
            final aguardando =
                snapshot.connectionState == ConnectionState.waiting;
            final cartoes =
                _cartoes.where((c) => c['creditData'] != null).toList();

            return PopupBranco(
              titulo: 'Meus limites',
              children: [
                if (aguardando)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: CircularProgressIndicator(color: ColorGreblu),
                    ),
                  )
                else if (cartoes.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Nenhum cartão de crédito conectado ainda.',
                      style: estiloTextoPopup,
                    ),
                  )
                else
                  ...cartoes.map((conta) {
                    final credito = _mapa(conta['creditData']);
                    final limite = _numero(credito['creditLimit']);
                    final disponivel = _numero(credito['availableCreditLimit']);
                    final usado = limite > disponivel ? limite - disponivel : 0.0;
                    final percentualUsado =
                        limite > 0 ? (usado / limite).clamp(0.0, 1.0) : 0.0;

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: CaixaPopup(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              conta['name']?.toString() ?? 'Cartão',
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
                              'Usado: ${_moeda(usado)}  •  Disponível: ${_moeda(disponivel)}',
                              style: estiloTextoPopup,
                            ),
                            Text(
                              'Limite total: ${_moeda(limite)}',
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

  Future<void> _abrirEntradasDoMes() async {
    mostrarPopupAnimado(
      context: context,
      builder: (dialogContext) {
        return FutureBuilder<void>(
          future: _carga,
          builder: (context, snapshot) {
            final aguardando =
                snapshot.connectionState == ConnectionState.waiting;

            return PopupBranco(
              titulo: 'Entradas do mês',
              children: [
                Text(
                  'Soma de todas as transações de crédito (entradas) do mês atual, considerando o banco selecionado ou todos os bancos conectados.',
                  style: estiloTextoPopup.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 16),
                if (aguardando)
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
                          _moeda(_entradasDoMes()),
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

  Widget _buildTabs() {
    return Row(
      children: List.generate(_tabs.length, (i) {
        final selected = _selectedTab == i;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              _searchController.clear();
              setState(() => _selectedTab = i);
            },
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

  Widget _buildSearch() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
            decoration: InputDecoration(
              hintText:
                  _selectedTab == 0 ? 'Buscar parcelas' : 'Buscar transações',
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
          onPressed: () {},
        ),
      ],
    );
  }

  List<Widget> _buildParcelamentos() {
    final cartoes = _cartoes;
    final indice =
        cartoes.isEmpty ? 0 : _currentPage.clamp(0, cartoes.length - 1);

    return [
      _buildCarrossel(cartoes),
      const SizedBox(height: 16),
      cartoes.isNotEmpty
          ? _buildResumoCard(cartoes[indice])
          : _buildResumoVazio(),
      const SizedBox(height: 16),
      _buildListaParcelamentos(
        cartoes.isEmpty ? null : cartoes[indice]['id'].toString(),
      ),
    ];
  }

  Widget _buildCarrossel(List<Map<String, dynamic>> cartoes) {
    if (cartoes.isEmpty) {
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
                    size: 36, color: ColorWhite.withValues(alpha: 0.7)),
                const SizedBox(height: 8),
                Text(
                  'Nenhum cartão cadastrado',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final atual = _currentPage.clamp(0, cartoes.length - 1);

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
            final ativo = i == atual;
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

  Widget _buildCartaoItem(Map<String, dynamic> conta) {
    final credito = _mapa(conta['creditData']);
    final marca = (credito['brand'] ?? '').toString();
    final final4 = _final4(conta['number']);
    final fechada =
        _dataIso(credito['balanceCloseDate'])?.isBefore(DateTime.now()) ?? false;
    final detalhe = [
      if (marca.isNotEmpty) marca,
      if (final4.isNotEmpty) '•••• $final4',
    ].join('  ');

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conta['name']?.toString() ?? 'Cartão',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.poppins(
                color: ColorWhite,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (detalhe.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                detalhe,
                style: GoogleFonts.poppins(
                  color: ColorWhite.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
            ],
            const Spacer(),
            Align(
              alignment: Alignment.bottomRight,
              child: Text(
                fechada ? 'Fatura fechada' : 'Fatura aberta',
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

  Widget _buildResumoCard(Map<String, dynamic> conta) {
    final hoje = DateTime.now();
    final credito = _mapa(conta['creditData']);
    final limite = _numero(credito['creditLimit']);
    final disponivel = _numero(credito['availableCreditLimit']);
    final usado = limite > disponivel ? limite - disponivel : 0.0;
    final pct = limite == 0 ? 0.0 : (usado / limite).clamp(0.0, 1.0);
    final vencimento = _dataIso(credito['balanceDueDate']);

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  conta['name']?.toString() ?? 'Cartão',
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
                _moeda(limite),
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
              _buildValorLabel(
                  _moeda(usado), 'Utilizado', CrossAxisAlignment.start),
              _buildValorLabel(
                  _moeda(disponivel), 'Disponível', CrossAxisAlignment.end),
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
                  vencimento == null
                      ? '—'
                      : '${vencimento.day} de ${_meses[vencimento.month - 1]}',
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

  Widget _buildListaParcelamentos(String? contaId) {
    final busca = _chave(_searchController.text);
    final itens = _parcelamentos()
        .where((t) =>
            (contaId == null || t.contaId == contaId) &&
            (busca.isEmpty || _chave(t.descricao).contains(busca)))
        .toList();

    if (itens.isEmpty) {
      return _buildVazio(
        Icons.credit_score_outlined,
        'Nenhum parcelamento encontrado',
      );
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Parcelas em andamento',
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < itens.length; i++) ...[
              if (i > 0)
                Divider(height: 24, color: ColorWhite.withValues(alpha: 0.2)),
              _itemParcelamento(itens[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemParcelamento(_Transacao t) {
    final atual = t.parcelaAtual!;
    final total = t.totalParcelas!;
    final restante = (total - atual) * t.valor.abs();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.descricao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: ColorWhite,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Parcela $atual de $total • ${_dataBr(t.data)}',
                    style: GoogleFonts.poppins(
                      color: ColorWhite.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _moeda(t.valor.abs()),
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  atual >= total ? 'Quitado' : 'Restam ${_moeda(restante)}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (atual / total).clamp(0.0, 1.0),
            minHeight: 5,
            backgroundColor: ColorWhite.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(ColorWhite),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildAssinaturas() {
    final lista = _assinaturas();
    final ativas = lista.where((a) => a.ativa).toList();
    final mensal = ativas.fold<double>(0, (soma, a) => soma + a.valor);
    final anual = mensal * 12;
    final media = ativas.isEmpty ? 0.0 : mensal / ativas.length;

    return [
      GlassCard(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assinaturas',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withValues(alpha: 0.7),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${ativas.length}',
                    style: GoogleFonts.poppins(
                      color: ColorWhite,
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      'Ativas',
                      style: GoogleFonts.poppins(
                        color: ColorWhite.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              Divider(height: 24, color: ColorWhite.withValues(alpha: 0.2)),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildValorLabel(
                      _moeda(anual), 'Projeção Anual', CrossAxisAlignment.start),
                  _buildValorLabel(
                      _moeda(media), 'Média/Serviço', CrossAxisAlignment.end),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 14),
      _buildFiltroConta(),
      const SizedBox(height: 14),
      if (lista.isEmpty)
        _buildVazio(Icons.subscriptions_outlined, 'Nenhuma assinatura encontrada')
      else
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                for (var i = 0; i < lista.length; i++) ...[
                  if (i > 0)
                    Divider(
                        height: 24, color: ColorWhite.withValues(alpha: 0.2)),
                  _itemAssinatura(lista[i]),
                ],
              ],
            ),
          ),
        ),
    ];
  }

  Widget _buildFiltroConta() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: ColorWhite.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorWhite.withValues(alpha: 0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: _contaFiltro,
                isExpanded: true,
                dropdownColor: ColorBlackGreen,
                iconEnabledColor: ColorWhite,
                style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Todas as contas'),
                  ),
                  ..._contas.map(
                    (c) => DropdownMenuItem<String?>(
                      value: c['id'].toString(),
                      child: Text(
                        c['name']?.toString() ?? 'Conta',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _contaFiltro = v),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _contaFiltro == null
              ? null
              : () => setState(() => _contaFiltro = null),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ColorWhite.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorWhite.withValues(alpha: 0.3)),
            ),
            child: Icon(
              _contaFiltro == null
                  ? Icons.filter_alt_outlined
                  : Icons.filter_alt_off_outlined,
              color: ColorWhite,
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemAssinatura(_Assinatura a) {
    final proxima = DateTime(a.ultima.year, a.ultima.month + 1, a.ultima.day);
    final cor = ColorWhite.withValues(alpha: a.ativa ? 1 : 0.5);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: ColorWhite.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.autorenew_rounded, color: cor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                a.nome,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: cor,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                a.ativa
                    ? '${a.contaNome} • próxima em ${proxima.day.toString().padLeft(2, '0')}/${proxima.month.toString().padLeft(2, '0')}'
                    : '${a.contaNome} • inativa desde ${_dataBr(a.ultima)}',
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _moeda(a.valor),
              style: GoogleFonts.poppins(
                color: cor,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '/mês',
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.6),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTransacoes() {
    final busca = _chave(_searchController.text);
    final filtradas = _transacoes
        .where((t) =>
            busca.isEmpty ||
            _chave(t.descricao).contains(busca) ||
            _chave(t.contaNome).contains(busca))
        .toList();

    if (filtradas.isEmpty) {
      return _buildVazio(
        Icons.receipt_long_outlined,
        'Nenhuma transação encontrada',
      );
    }

    final visiveis = filtradas.take(_limiteTransacoes).toList();

    return Column(
      children: [
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                for (var i = 0; i < visiveis.length; i++) ...[
                  if (i > 0)
                    Divider(
                        height: 24, color: ColorWhite.withValues(alpha: 0.2)),
                  _itemTransacao(visiveis[i]),
                ],
              ],
            ),
          ),
        ),
        if (filtradas.length > visiveis.length)
          TextButton(
            onPressed: () => setState(() => _limiteTransacoes += 30),
            child: Text(
              'Ver mais',
              style: GoogleFonts.poppins(color: ColorWhite),
            ),
          ),
      ],
    );
  }

  Widget _itemTransacao(_Transacao t) {
    final entrada = t.valor > 0;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.descricao,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${_dataBr(t.data)} • ${t.contaNome}',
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
          '${entrada ? '+' : '-'} ${_moeda(t.valor.abs())}',
          style: GoogleFonts.poppins(
            color: entrada ? Colors.greenAccent : ColorWhite,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}