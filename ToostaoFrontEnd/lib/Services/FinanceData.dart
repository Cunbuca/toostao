import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../Models/CardModel.dart';
import 'PluggyServicesDART.dart';

class FinanceSnapshot {
  final List<Map<String, dynamic>> contas;
  final Map<String, Map<String, dynamic>> bancosPorItem;
  final Map<String, List<Map<String, dynamic>>> transacoesPorConta;
  final DateTime carregadoEm;
  final String? itemSelecionado;

  FinanceSnapshot({
    required this.contas,
    required this.bancosPorItem,
    required this.transacoesPorConta,
    DateTime? carregadoEm,
    this.itemSelecionado,
  }) : carregadoEm = carregadoEm ?? DateTime.now();

  static double numero(dynamic v) => double.tryParse('$v') ?? 0.0;

  static DateTime? data(dynamic v) => v == null ? null : DateTime.tryParse('$v');

  static bool ehDespesa(Map<String, dynamic> t) {
    final tipo = '${t['type'] ?? ''}'.toUpperCase();
    if (tipo == 'DEBIT') return true;
    if (tipo == 'CREDIT') return false;
    return numero(t['amount']) < 0;
  }

  static bool ehPagamentoDeFatura(Map<String, dynamic> t) {
    final texto = '${t['category'] ?? ''} ${t['description'] ?? ''}'.toLowerCase();
    return texto.contains('fatura') ||
        texto.contains('credit card payment') ||
        texto.contains('pagamento de cartão') ||
        texto.contains('pagamento de cartao');
  }

  List<Map<String, dynamic>> get bancos => bancosPorItem.values.toList();

  bool temBanco(String itemId) =>
      bancosPorItem.containsKey(itemId) ||
      contas.any((c) => '${c['itemId']}' == itemId);

  String? get nomeBancoSelecionado {
    final id = itemSelecionado;
    if (id == null) return null;
    final nome = bancosPorItem[id]?['name'];
    return nome == null ? null : '$nome';
  }

  FinanceSnapshot somenteBanco(String? itemId) {
    if (itemId == null || !temBanco(itemId)) return this;

    final filtradas =
        contas.where((c) => '${c['itemId']}' == itemId).toList();
    final ids = filtradas.map((c) => '${c['id']}').toSet();

    final transacoes = <String, List<Map<String, dynamic>>>{};
    transacoesPorConta.forEach((id, lista) {
      if (ids.contains(id)) transacoes[id] = lista;
    });

    return FinanceSnapshot(
      contas: filtradas,
      bancosPorItem: bancosPorItem,
      transacoesPorConta: transacoes,
      carregadoEm: carregadoEm,
      itemSelecionado: itemId,
    );
  }

  String nomeDoBanco(Map<String, dynamic> conta) {
    final item = bancosPorItem['${conta['itemId']}'];
    final nome = item?['name'];
    return nome == null ? 'Banco conectado' : '$nome';
  }

  String? logoDoBanco(Map<String, dynamic> conta) {
    final logo = bancosPorItem['${conta['itemId']}']?['logoUrl'];
    return logo == null ? null : '$logo';
  }

  List<Map<String, dynamic>> get contasCorrentes =>
      contas.where((c) => c['type'] == 'BANK').toList();

  List<Map<String, dynamic>> get contasCartao =>
      contas.where((c) => c['type'] == 'CREDIT').toList();

  String tipoDaConta(Map<String, dynamic> c) {
    switch ('${c['subtype']}') {
      case 'CHECKING_ACCOUNT':
        return 'Conta Corrente';
      case 'SAVINGS_ACCOUNT':
        return 'Poupança';
      default:
        return '${c['name'] ?? 'Conta'}';
    }
  }

  double get saldoContasCorrentes =>
      contasCorrentes.fold<double>(0, (s, c) => s + numero(c['balance']));

  List<CardModel> get cartoes {
    final hoje = DateTime.now();

    return contasCartao.map((c) {
      final credito = (c['creditData'] is Map)
          ? Map<String, dynamic>.from(c['creditData'] as Map)
          : <String, dynamic>{};

      final limite = numero(credito['creditLimit']);
      final disponivel = numero(credito['availableCreditLimit']);
      final vencimento = data(credito['balanceDueDate']);
      final fechamento = data(credito['balanceCloseDate']);
      final digitos = '${c['number'] ?? ''}'.replaceAll(RegExp(r'[^0-9]'), '');
      final final4 = digitos.length >= 4
          ? digitos.substring(digitos.length - 4)
          : '----';

      return CardModel(
        nome: '${c['name'] ?? 'Cartão'}',
        tipo: 'Crédito',
        final4: final4,
        ano: hoje.year,
        limite: limite,
        utilizado: limite - disponivel < 0 ? 0.0 : limite - disponivel,
        diaVencimento: vencimento?.day ?? 1,
        faturaFechada: fechamento != null && !fechamento.isAfter(hoje),
      );
    }).toList();
  }

  List<Map<String, dynamic>> get todasTransacoes {
    final lista = <Map<String, dynamic>>[];

    for (final conta in contas) {
      final lancamentos = transacoesPorConta['${conta['id']}'] ?? const [];
      for (final t in lancamentos) {
        lista.add({...t, '_conta': '${conta['name'] ?? 'Conta'}'});
      }
    }

    lista.sort((a, b) {
      final da = data(a['date']) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = data(b['date']) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });
    return lista;
  }

  List<double> gastosPorDia(int ano, int mes) {
    final dias = DateTime(ano, mes + 1, 0).day;
    final soma = List<double>.filled(dias, 0);

    for (final t in todasTransacoes) {
      if (!ehDespesa(t) || ehPagamentoDeFatura(t)) continue;
      final d = data(t['date']);
      if (d == null || d.year != ano || d.month != mes) continue;
      soma[d.day - 1] += numero(t['amount']).abs();
    }
    return soma;
  }

  double gastosDoDia(DateTime dia) =>
      gastosPorDia(dia.year, dia.month)[dia.day - 1];

  double entradasDoDia(DateTime dia) {
    var soma = 0.0;
    for (final conta in contasCorrentes) {
      final lancamentos = transacoesPorConta['${conta['id']}'] ?? const [];
      for (final t in lancamentos) {
        if (ehDespesa(t) || ehPagamentoDeFatura(t)) continue;
        final d = data(t['date']);
        if (d == null ||
            d.year != dia.year ||
            d.month != dia.month ||
            d.day != dia.day) {
          continue;
        }
        soma += numero(t['amount']).abs();
      }
    }
    return soma;
  }

  List<Map<String, dynamic>> get parcelamentos {
    final lista = <Map<String, dynamic>>[];

    for (final t in todasTransacoes) {
      final meta = t['creditCardMetadata'];
      if (meta is! Map) continue;

      final total = int.tryParse('${meta['totalInstallments']}') ?? 0;
      final atual = int.tryParse('${meta['installmentNumber']}') ?? 0;
      if (total <= 1) continue;

      final valor = numero(t['amount']).abs();
      lista.add({
        'nome': '${t['description'] ?? 'Compra parcelada'}',
        'conta': '${t['_conta']}',
        'parcelaAtual': atual,
        'totalParcelas': total,
        'valorParcela': valor,
        'restante': valor * (total - atual > 0 ? total - atual : 0),
        'data': t['date'],
      });
    }
    return lista;
  }

  List<Map<String, dynamic>> get assinaturas {
    final grupos = <String, List<Map<String, dynamic>>>{};

    for (final t in todasTransacoes) {
      if (!ehDespesa(t) || ehPagamentoDeFatura(t)) continue;
      if (t['creditCardMetadata'] is Map &&
          (int.tryParse(
                      '${(t['creditCardMetadata'] as Map)['totalInstallments']}') ??
                  0) >
              1) {
        continue;
      }

      final chave = '${t['description'] ?? ''}'
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-zà-ú ]'), '')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      if (chave.isEmpty) continue;
      grupos.putIfAbsent(chave, () => []).add(t);
    }

    final resultado = <Map<String, dynamic>>[];

    grupos.forEach((chave, lancamentos) {
      final meses = lancamentos
          .map((t) => data(t['date']))
          .whereType<DateTime>()
          .map((d) => d.year * 12 + d.month)
          .toSet();
      if (meses.length < 2) return;

      final valores = lancamentos.map((t) => numero(t['amount']).abs()).toList();
      final media = valores.reduce((a, b) => a + b) / valores.length;
      final maior = valores.reduce((a, b) => a > b ? a : b);
      final menor = valores.reduce((a, b) => a < b ? a : b);
      if (media == 0 || (maior - menor) / media > 0.10) return;

      final ultima = lancamentos.first;
      final dUltima = data(ultima['date']);

      resultado.add({
        'nome': '${ultima['description']}',
        'conta': '${ultima['_conta']}',
        'valorMensal': numero(ultima['amount']).abs(),
        'proximaCobranca': dUltima == null
            ? null
            : DateTime(dUltima.year, dUltima.month + 1, dUltima.day),
        'pagamentosFeitos': meses.length,
      });
    });

    resultado.sort((a, b) =>
        (b['valorMensal'] as double).compareTo(a['valorMensal'] as double));
    return resultado;
  }
}

class FinanceData {
  static final PluggyService _service = PluggyService();
  static Future<FinanceSnapshot>? _cache;
  static DateTime? _cacheEm;
  static const _validade = Duration(seconds: 45);

  static const String _chaveSelecao = 'bancoSelecionado';
  static String? _selecionado;
  static bool _selecaoRestaurada = false;
  static DateTime? _selecaoMudouEm;

  static final ValueNotifier<int> versao = ValueNotifier<int>(0);

  static String? get bancoSelecionado => _selecionado;

  static Future<void> _restaurarSelecao() async {
    if (_selecaoRestaurada) return;
    _selecaoRestaurada = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _selecionado = prefs.getString(_chaveSelecao);
    } catch (e) {
      debugPrint('Erro ao restaurar o banco selecionado: $e');
    }
  }

  static Future<void> _salvarSelecao() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = _selecionado;
      if (id == null) {
        await prefs.remove(_chaveSelecao);
      } else {
        await prefs.setString(_chaveSelecao, id);
      }
    } catch (e) {
      debugPrint('Erro ao salvar o banco selecionado: $e');
    }
  }

  static Future<void> selecionarBanco(String? itemId) async {
    _selecaoRestaurada = true;
    _selecionado = itemId;
    _selecaoMudouEm = DateTime.now();
    versao.value++;
    await _salvarSelecao();
  }

  static Future<FinanceSnapshot> _carregarBruto({
    bool forcar = false,
    bool qualquerCache = false,
  }) {
    if (qualquerCache && _cache != null) return _cache!;

    final valido = _cache != null &&
        _cacheEm != null &&
        DateTime.now().difference(_cacheEm!) < _validade;

    if (!forcar && valido) return _cache!;

    _cacheEm = DateTime.now();
    _cache = _buscar().catchError((Object e) {
      _cache = null;
      _cacheEm = null;
      throw e;
    });
    return _cache!;
  }

  static Future<FinanceSnapshot> carregar({bool forcar = false}) async {
    await _restaurarSelecao();

    final mudouAgora = _selecaoMudouEm != null &&
        DateTime.now().difference(_selecaoMudouEm!) < const Duration(seconds: 2);

    final bruto = await _carregarBruto(
      forcar: forcar && !(mudouAgora && _cache != null),
      qualquerCache: mudouAgora,
    );

    final id = _selecionado;
    if (id != null && !bruto.temBanco(id)) {
      _selecionado = null;
      await _salvarSelecao();
    }

    return bruto.somenteBanco(_selecionado);
  }

  static void invalidar() {
    _cache = null;
    _cacheEm = null;
    versao.value++;
  }

  static Future<FinanceSnapshot> _buscar() async {
    final respostas = await Future.wait([
      _service.buscarContas(),
      _service.buscarBancosVinculados(),
    ]);

    final contas = respostas[0]
        .whereType<Map>()
        .map((c) => Map<String, dynamic>.from(c))
        .toList();

    final bancos = <String, Map<String, dynamic>>{};
    for (final b in respostas[1].whereType<Map>()) {
      final id = b['itemId']?.toString();
      if (id != null) bancos[id] = Map<String, dynamic>.from(b);
    }

    final transacoes = <String, List<Map<String, dynamic>>>{};
    await Future.wait(contas.map((conta) async {
      final id = conta['id']?.toString();
      if (id == null) return;
      try {
        final lista = await _service.buscarTransacoes(id);
        transacoes[id] = lista
            .whereType<Map>()
            .map((t) => Map<String, dynamic>.from(t))
            .toList();
      } catch (e) {
        debugPrint('Erro ao buscar transações da conta $id: $e');
        transacoes[id] = [];
      }
    }));

    return FinanceSnapshot(
      contas: contas,
      bancosPorItem: bancos,
      transacoesPorConta: transacoes,
    );
  }
}
