import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Services/FinanceData.dart';
import '../Services/PluggyServicesDART.dart';
import '../Widgets/GlassCard.dart';
import 'ConnectBankScreen.dart';
import '../Widgets/PopupAnimado.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// TELA "RITMO DE GASTOS"
/// Sem AppBar/header próprio — vive dentro da "casca" (MainScreen) que já
/// fornece o topo e a bottom nav.
///
/// Dados:
///  - Contas e gastos: vêm da Pluggy (FinanceData), automaticamente.
///  - Novos bancos são conectados pela ConnectBankScreen.
class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final PluggyService pluggyService = PluggyService();

  FinanceSnapshot? _dados;
  bool _carregando = true;
  bool _erro = false;

  @override
  void initState() {
    super.initState();
    FinanceData.versao.addListener(_aoInvalidar);
    _carregar();
  }

  // Um banco foi conectado/desconectado: busca tudo de novo.
  void _aoInvalidar() => _carregar(forcar: true);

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
      debugPrint('Erro ao carregar o ritmo de gastos: $e');
      if (!mounted) return;
      setState(() {
        _erro = true;
        _carregando = false;
      });
    }
  }

  // ------------------------------------------------------------ ações

  /// Abre a tela para conectar outro banco e recarrega os dados ao voltar.
  Future<void> _adicionarBanco() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConnectBankScreen()),
    );

    if (!mounted) return;
    _carregar(forcar: true);
  }

  /// Lista os bancos vinculados (só visualização) em pop-up.
  Future<void> _abrirBancosVinculados() async {
    mostrarPopupAnimado(
      context: context,
      builder: (dialogContext) {
        return FutureBuilder<List<dynamic>>(
          future: pluggyService.buscarBancosVinculados(),
          builder: (context, snapshot) {
            return PopupBranco(
              titulo: 'Bancos vinculados',
              children: [
                if (snapshot.connectionState == ConnectionState.waiting)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: CircularProgressIndicator(color: ColorGreblu),
                    ),
                  )
                else if (!snapshot.hasData || snapshot.data!.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Nenhum banco vinculado ainda.',
                      style: estiloTextoPopup,
                    ),
                  )
                else
                  ...snapshot.data!.map((banco) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: CaixaPopup(
                        child: Row(
                          children: [
                            if (banco['logoUrl'] != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  banco['logoUrl'],
                                  width: 32,
                                  height: 32,
                                  errorBuilder: (_, __, ___) => Icon(
                                    Icons.account_balance,
                                    color: ColorGreblu,
                                  ),
                                ),
                              )
                            else
                              Icon(Icons.account_balance, color: ColorGreblu),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                banco['name'] ??
                                    banco['nome'] ??
                                    'Banco conectado',
                                style: estiloTextoPopup,
                              ),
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

  /// Abre o modal com os bancos vinculados para desconectar.
  Future<void> _abrirDesconectarBanco() async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: ColorBlackGreen,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return FutureBuilder<List<dynamic>>(
              future: pluggyService.buscarBancosVinculados(),
              builder: (context, snapshot) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Desconectar banco', style: AppTextStyles.subtitle2),
                      const SizedBox(height: 16),
                      if (snapshot.connectionState == ConnectionState.waiting)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (!snapshot.hasData || snapshot.data!.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            'Nenhum banco vinculado ainda.',
                            style: AppTextStyles.text1,
                          ),
                        )
                      else
                        ...snapshot.data!.map((banco) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: GlassCard(
                              child: Row(
                                children: [
                                  Icon(Icons.account_balance,
                                      color: ColorWhite),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      banco['name'] ?? 'Banco conectado',
                                      style: AppTextStyles.text1,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () async {
                                      final removido = await pluggyService
                                          .desconectarBanco(banco['itemId']);

                                      if (!mounted) return;

                                      if (removido) {
                                        Navigator.pop(sheetContext);
                                        ScaffoldMessenger.of(this.context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content:
                                                Text('Banco desconectado.'),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(this.context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Não foi possível desconectar. Tente de novo.'),
                                          ),
                                        );
                                      }
                                    },
                                    child: const Text(
                                      'Desconectar',
                                      style: TextStyle(color: Colors.redAccent),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );

    if (!mounted) return;
    _carregar(forcar: true); // atualiza a tela depois de fechar o modal
  }

  // ----------------------------------------------------------- helpers

  String _moeda(double v) => 'R\$ ${v.toStringAsFixed(2)}';

  List<double> _acumulado(List<double> diario, {int? ate}) {
    final n = ate ?? diario.length;
    var soma = 0.0;
    final resultado = <double>[];
    for (var i = 0; i < n; i++) {
      soma += diario[i];
      resultado.add(soma);
    }
    return resultado;
  }

  @override
  void dispose() {
    FinanceData.versao.removeListener(_aoInvalidar);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: ColorGreblu,
      child: RefreshIndicator(
        onRefresh: () => _carregar(forcar: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            const SizedBox(height: 12),
            _buildRitmoGastosCard(),
            const SizedBox(height: 20),
            _buildContasCorrentesCard(),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------ ritmo

  Widget _buildRitmoGastosCard() {
    final dados = _dados;
    final hoje = DateTime.now();

    var totalMes = 0.0;
    var variacao = ''; // texto do comparativo com o mês passado
    var atual = <double>[];
    var anterior = <double>[];

    if (dados != null) {
      final mesPassado = DateTime(hoje.year, hoje.month - 1, 1);
      final diarioAtual = dados.gastosPorDia(hoje.year, hoje.month);
      final diarioAnterior =
          dados.gastosPorDia(mesPassado.year, mesPassado.month);

      atual = _acumulado(diarioAtual, ate: hoje.day);
      anterior = _acumulado(diarioAnterior);
      totalMes = atual.isEmpty ? 0 : atual.last;

      final dia = hoje.day < anterior.length ? hoje.day : anterior.length;
      final anteriorAteHoje = dia == 0 ? 0.0 : anterior[dia - 1];

      if (anteriorAteHoje > 0) {
        final pct = (totalMes - anteriorAteHoje) / anteriorAteHoje * 100;
        variacao =
            '${pct >= 0 ? '▲' : '▼'} ${pct.abs().toStringAsFixed(0)}% vs mês passado';
      } else {
        variacao = 'Sem dados do mês passado';
      }
    }

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ritmo de gastos',
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _carregando && dados == null ? '...' : _moeda(totalMes),
              style: GoogleFonts.poppins(
                color: ColorWhite,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            if (variacao.isNotEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: ColorWhite.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  variacao,
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.9),
                    fontSize: 11,
                  ),
                ),
              ),
            const SizedBox(height: 14),
            if (_carregando && dados == null)
              const SizedBox(
                height: 120,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_erro && dados == null)
              _buildErro()
            else ...[
              AspectRatio(
                aspectRatio: 1.6,
                child: CustomPaint(
                  painter: _RitmoPainter(atual: atual, anterior: anterior),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _legenda(ColorWhite, 'Este mês'),
                  const SizedBox(width: 16),
                  _legenda(ColorWhite.withValues(alpha: 0.4), 'Mês passado'),
                ],
              ),
              if (dados != null && dados.contas.isEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Conecte um banco na tela inicial para ver seus gastos.',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _legenda(Color cor, String texto) {
    return Row(
      children: [
        Container(width: 14, height: 3, color: cor),
        const SizedBox(width: 6),
        Text(
          texto,
          style: GoogleFonts.poppins(
            color: ColorWhite.withValues(alpha: 0.7),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildErro() {
    return Column(
      children: [
        Text(
          'Não foi possível carregar seus dados.',
          style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
        ),
        TextButton(
          onPressed: () => _carregar(forcar: true),
          child: Text(
            'Tentar de novo',
            style: GoogleFonts.poppins(color: ColorWhite),
          ),
        ),
      ],
    );
  }

  // ----------------------------------------------------------- contas

  Widget _buildContasCorrentesCard() {
    final dados = _dados;
    final contasPluggy =
        dados?.contasCorrentes ?? const <Map<String, dynamic>>[];

    final total = dados?.saldoContasCorrentes ?? 0;
    final quantidade = contasPluggy.length;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Contas Correntes',
              style: GoogleFonts.poppins(
                color: ColorWhite.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _carregando && dados == null ? '...' : _moeda(total),
              style: GoogleFonts.poppins(
                color: ColorWhite,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),

            // Contas vindas da Pluggy
            ...contasPluggy.map((conta) {
              final d = dados!; // só há contas da Pluggy quando dados != null
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildContaItem(
                  banco: d.nomeDoBanco(conta),
                  tipo: d.tipoDaConta(conta),
                  valor: _moeda(FinanceSnapshot.numero(conta['balance'])),
                  logoUrl: d.logoDoBanco(conta),
                ),
              );
            }),

            // Conectar outro banco (Pluggy)
            _botaoAcao(
              icone: Icons.add_circle_outline,
              texto: 'Adicionar outro banco',
              onTap: _adicionarBanco,
            ),
            const SizedBox(height: 10),

            // Bancos vinculados (só visualização)
            _botaoAcao(
              icone: Icons.account_balance_outlined,
              texto: 'Bancos vinculados',
              onTap: _abrirBancosVinculados,
            ),
            const SizedBox(height: 10),

            // Desconectar banco
            _botaoAcao(
              icone: Icons.link_off,
              texto: 'Desconectar banco',
              cor: Colors.redAccent,
              onTap: _abrirDesconectarBanco,
            ),

            Divider(height: 28, color: ColorWhite.withValues(alpha: 0.2)),
            Text(
              '$quantidade ${quantidade == 1 ? 'Conta Cadastrada' : 'Contas Cadastradas'}',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: ColorWhite.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botaoAcao({
    required IconData icone,
    required String texto,
    required VoidCallback onTap,
    Color? cor,
  }) {
    final c = cor ?? ColorWhite;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 18, color: c),
            const SizedBox(width: 6),
            Text(
              texto,
              style: GoogleFonts.poppins(
                color: c,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContaItem({
    required String banco,
    required String tipo,
    required String valor,
    String? logoUrl,
  }) {
    final iconePadrao =
        Icon(Icons.account_balance, color: ColorWhite, size: 30);

    return Row(
      children: [
        if (logoUrl != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              logoUrl,
              width: 30,
              height: 30,
              errorBuilder: (_, __, ___) => iconePadrao,
            ),
          )
        else
          iconePadrao,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                banco,
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                tipo,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: ColorWhite.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
        Text(
          valor,
          style: GoogleFonts.poppins(
            color: ColorWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Gasto acumulado dia a dia: linha cheia = este mês, linha apagada = mês passado.
class _RitmoPainter extends CustomPainter {
  final List<double> atual;
  final List<double> anterior;

  _RitmoPainter({required this.atual, required this.anterior});

  @override
  void paint(Canvas canvas, Size size) {
    final grade = Paint()
      ..color = ColorWhite.withValues(alpha: 0.2)
      ..strokeWidth = 1;

    // linha de base e uma linha no meio
    canvas.drawLine(
        Offset(0, size.height), Offset(size.width, size.height), grade);
    canvas.drawLine(
        Offset(0, size.height / 2), Offset(size.width, size.height / 2), grade);

    final dias =
        anterior.length > atual.length ? anterior.length : atual.length;
    if (dias < 2) return;

    var maximo = 1.0;
    for (final v in [...atual, ...anterior]) {
      if (v > maximo) maximo = v;
    }

    Offset ponto(int i, double valor) => Offset(
          i / (dias - 1) * size.width,
          size.height - (valor / maximo) * (size.height - 6) - 3,
        );

    void linha(List<double> valores, Paint pincel) {
      if (valores.length < 2) return;
      final caminho = Path()
        ..moveTo(ponto(0, valores[0]).dx, ponto(0, valores[0]).dy);
      for (var i = 1; i < valores.length; i++) {
        final p = ponto(i, valores[i]);
        caminho.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(caminho, pincel);
    }

    linha(
      anterior,
      Paint()
        ..color = ColorWhite.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    if (atual.length >= 2) {
      // área suave embaixo da linha do mês atual
      final area = Path()..moveTo(0, size.height);
      for (var i = 0; i < atual.length; i++) {
        final p = ponto(i, atual[i]);
        area.lineTo(p.dx, p.dy);
      }
      area.lineTo(ponto(atual.length - 1, 0).dx, size.height);
      area.close();
      canvas.drawPath(
        area,
        Paint()..color = ColorWhite.withValues(alpha: 0.12),
      );
    }

    linha(
      atual,
      Paint()
        ..color = ColorWhite
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    if (atual.isNotEmpty) {
      canvas.drawCircle(
        ponto(atual.length - 1, atual.last),
        4,
        Paint()..color = ColorWhite,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RitmoPainter old) =>
      old.atual != atual || old.anterior != anterior;
}