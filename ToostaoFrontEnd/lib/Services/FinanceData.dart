import 'package:flutter/foundation.dart';

import '../Models/CardModel.dart';
import 'PluggyServicesDART.dart';

/// Everything the "Análise de renda" and "Ritmo de gastos" screens need,
/// loaded once from the Pluggy endpoints and shared between both screens.
///
/// Conventions (same as HomePage): a transaction is an expense when Pluggy
/// says type == DEBIT (or, if the type is missing, when the amount is < 0).
class FinanceSnapshot {
  final List<Map<String, dynamic>> contas;
  final Map<String, Map<String, dynamic>> bancosPorItem;
  final Map<String, List<Map<String, dynamic>>> transacoesPorConta;
  final DateTime carregadoEm;

  FinanceSnapshot({
    required this.contas,
    required this.bancosPorItem,
    required this.transacoesPorConta,
  }) : carregadoEm = DateTime.now();

  // ---------------------------------------------------------------- helpers

  static double numero(dynamic v) => double.tryParse('$v') ?? 0.0;

  /// Pluggy dates come as ISO strings in UTC ("2026-10-05T00:00:00.000Z").
  /// They are calendar dates, so the UTC components are used as they are.
  static DateTime? data(dynamic v) => v == null ? null : DateTime.tryParse('$v');

  static bool ehDespesa(Map<String, dynamic> t) {
    final tipo = '${t['type'] ?? ''}'.toUpperCase();
    if (tipo == 'DEBIT') return true;
    if (tipo == 'CREDIT') return false;
    return numero(t['amount']) < 0;
  }

  /// Paying the card bill from the checking account would count the same money
  /// twice (the purchases on the card + the payment), so those are ignored.
  static bool ehPagamentoDeFatura(Map<String, dynamic> t) {
    final texto = '${t['category'] ?? ''} ${t['description'] ?? ''}'.toLowerCase();
    return texto.contains('fatura') ||
        texto.contains('credit card payment') ||
        texto.contains('pagamento de cartão') ||
        texto.contains('pagamento de cartao');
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

  // ------------------------------------------------------------------ contas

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

  // ----------------------------------------------------------------- cartões

  /// Credit accounts from Pluggy turned into the CardModel the UI already uses.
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

  // ------------------------------------------------------------- transações

  /// Every transaction of every account, newest first, with the account name.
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

  // ------------------------------------------------------------------ gastos

  /// Expenses of a month, summed per day (index 0 = day 1).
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

    /// Gastos de um dia (mesmas regras do gráfico).
  double gastosDoDia(DateTime dia) =>
    gastosPorDia(dia.year, dia.month)[dia.day - 1];

    /// Entradas de um dia nas contas correntes (ignora pagamento de fatura).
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

  // ------------------------------------------------------------ parcelamentos

  /// Card purchases split into installments (Pluggy: creditCardMetadata).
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

  // -------------------------------------------------------------- assinaturas

  /// ESTIMATE: Pluggy has no "subscription" concept. An expense is treated as a
  /// subscription when the same description shows up in 2+ different months
  /// with almost the same amount (within 10%).
  List<Map<String, dynamic>> get assinaturas {
    final grupos = <String, List<Map<String, dynamic>>>{};

    for (final t in todasTransacoes) {
      if (!ehDespesa(t) || ehPagamentoDeFatura(t)) continue;
      if (t['creditCardMetadata'] is Map &&
          (int.tryParse('${(t['creditCardMetadata'] as Map)['totalInstallments']}') ?? 0) > 1) {
        continue; // installments are listed on their own tab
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

      // lancamentos is already newest first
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

  /// Loads accounts, bank names and transactions from the API. Both screens
  /// call this at the same time, so the result is shared for 45 seconds.
  static Future<FinanceSnapshot> carregar({bool forcar = false}) {
    final valido = _cache != null &&
        _cacheEm != null &&
        DateTime.now().difference(_cacheEm!) < _validade;

    if (!forcar && valido) return _cache!;

    _cacheEm = DateTime.now();
    _cache = _buscar().catchError((Object e) {
      // do not keep a failed load around
      _cache = null;
      _cacheEm = null;
      throw e;
    });
    return _cache!;
  }

  /// Incremented every time the data becomes stale (bank connected or
  /// disconnected). The screens listen to it and reload by themselves.
  static final ValueNotifier<int> versao = ValueNotifier<int>(0);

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
