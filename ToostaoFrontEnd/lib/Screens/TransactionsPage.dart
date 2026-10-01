import 'package:flutter/material.dart';
import '../Services/PluggyServicesDART.dart';

class TransactionsPage extends StatefulWidget {
  final Map conta;

  const TransactionsPage({
    super.key,
    required this.conta,
  });

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final PluggyService pluggyService = PluggyService();

  bool carregando = true;
  List transacoes = [];

  @override
  void initState() {
    super.initState();
    carregarTransacoes();
  }

  Future<void> carregarTransacoes() async {
    setState(() {
      carregando = true;
    });

    try {
      final accountId = widget.conta['id'].toString();
      final resultado = await pluggyService.buscarTransacoes(accountId);

      setState(() {
        transacoes = resultado;
      });
    } catch (e) {
      print("Erro transações: $e");
    } finally {
      setState(() {
        carregando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Transações - ${widget.conta['name']}"),
      ),

      body: carregando
          ? const Center(child: CircularProgressIndicator())
          : transacoes.isEmpty
              ? const Center(
                  child: Text("Nenhuma transação encontrada"),
                )
              : RefreshIndicator(
                  onRefresh: carregarTransacoes,
                  child: ListView.builder(
                    itemCount: transacoes.length,
                    itemBuilder: (context, index) {
                      final item = transacoes[index];

                      return ListTile(
                        title: Text(item['description'] ?? "Transação"),
                        subtitle: Text(item['date'] ?? ""),
                        trailing: Text("R\$ ${item['amount']}"),
                      );
                    },
                  ),
                ),
    );
  }
}