import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Widgets/GlassCard.dart';

class SubscriptionsTab extends StatefulWidget {
  final List<Map<String, dynamic>> assinaturas;

  const SubscriptionsTab({super.key, this.assinaturas = const []});

  @override
  State<SubscriptionsTab> createState() => _SubscriptionsTabState();
}

class _SubscriptionsTabState extends State<SubscriptionsTab> {
  static const _todasContas = 'Todas as contas';
  String _contaSelecionada = _todasContas;

  String _moeda(num v) => 'R\$ ${v.toStringAsFixed(2)}';

  String _data(dynamic v) {
    final d = v is DateTime ? v : DateTime.tryParse('$v');
    if (d == null) return '--/--/----';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  List<String> get _contas {
    final nomes =
        widget.assinaturas.map((a) => '${a['conta']}').toSet().toList()..sort();
    return [_todasContas, ...nomes];
  }

  List<Map<String, dynamic>> get _filtradas {
    if (_contaSelecionada == _todasContas) return widget.assinaturas;
    return widget.assinaturas
        .where((a) => '${a['conta']}' == _contaSelecionada)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // se a conta selecionada deixou de existir (ex: dados atualizados), volta pro "todas"
    if (!_contas.contains(_contaSelecionada)) {
      _contaSelecionada = _todasContas;
    }

    final lista = _filtradas;

    return Column(
      children: [
        _buildResumoCard(lista),
        const SizedBox(height: 16),
        _buildFiltros(),
        const SizedBox(height: 16),
        if (lista.isEmpty)
          _buildVazio()
        else
          ...lista.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildItem(a),
            ),
          ),
      ],
    );
  }

  // ---------- Resumo ----------
  Widget _buildResumoCard(List<Map<String, dynamic>> lista) {
    final total = lista.fold<double>(
        0, (soma, a) => soma + (a['valorMensal'] as num).toDouble());
    final projecaoAnual = total * 12;
    final media = lista.isEmpty ? 0.0 : total / lista.length;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Assinaturas',
              style: GoogleFonts.poppins(
                color: ColorWhite.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${lista.length}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    'Ativas',
                    style: GoogleFonts.poppins(
                      color: ColorWhite.withOpacity(0.6),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            Divider(height: 28, color: ColorWhite.withOpacity(0.2)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIndicador('Projeção Anual', _moeda(projecaoAnual),
                    CrossAxisAlignment.start),
                _buildIndicador(
                    'Média/Serviço', _moeda(media), CrossAxisAlignment.end),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndicador(
      String titulo, String valor, CrossAxisAlignment alinhamento) {
    return Column(
      crossAxisAlignment: alinhamento,
      children: [
        Text(
          titulo,
          style: GoogleFonts.poppins(
            color: ColorWhite.withOpacity(0.7),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          valor,
          style: GoogleFonts.poppins(
            color: ColorWhite,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ---------- Filtro por conta ----------
  Widget _buildFiltros() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: ColorWhite.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ColorWhite.withOpacity(0.3)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _contaSelecionada,
                isExpanded: true,
                dropdownColor: ColorGreblu,
                iconEnabledColor: ColorWhite,
                style: GoogleFonts.poppins(color: ColorWhite, fontSize: 13),
                items: _contas
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) =>
                    setState(() => _contaSelecionada = v ?? _todasContas),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          decoration: BoxDecoration(
            color: ColorWhite.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ColorWhite.withOpacity(0.3)),
          ),
          child: IconButton(
            icon: Icon(Icons.filter_alt_outlined, color: ColorWhite),
            onPressed: () {
              // TODO: abrir filtros
            },
          ),
        ),
      ],
    );
  }

  // ---------- Item da lista ----------
  Widget _buildItem(Map<String, dynamic> a) {
    final pagamentos = (a['pagamentosFeitos'] ?? 0) as int;

    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: ColorWhite.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.subscriptions_outlined, color: ColorWhite),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${a['nome']}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Próximo em ${_data(a['proximaCobranca'])}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                Text(
                  '$pagamentos ${pagamentos == 1 ? 'Pagamento' : 'Pagamentos'}',
                  style: GoogleFonts.poppins(
                    color: ColorWhite.withOpacity(0.6),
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
                _moeda(a['valorMensal'] as num),
                style: GoogleFonts.poppins(
                  color: ColorWhite,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '/mês',
                style: GoogleFonts.poppins(
                  color: ColorWhite.withOpacity(0.6),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Estado vazio ----------
  Widget _buildVazio() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Icon(Icons.subscriptions_outlined,
                size: 36, color: ColorWhite.withOpacity(0.7)),
            const SizedBox(height: 8),
            Text(
              'Nenhuma assinatura encontrada',
              style: GoogleFonts.poppins(
                color: ColorWhite.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}