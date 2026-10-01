class CardModel {
  final String nome;
  final String tipo; // 'Crédito' ou 'Débito'
  final String final4;
  final int ano;
  final double limite;
  final double utilizado;
  final int diaVencimento;
  final bool faturaFechada;

  const CardModel({
    required this.nome,
    required this.tipo,
    required this.final4,
    required this.ano,
    required this.limite,
    required this.utilizado,
    required this.diaVencimento,
    this.faturaFechada = false,
  });

  double get disponivel => limite - utilizado;
}