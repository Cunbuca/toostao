import 'package:flutter/material.dart';
import 'package:flutter_pluggy_connect/flutter_pluggy_connect.dart';
import '../Services/PluggyServicesDART.dart';

class ConnectBankScreen extends StatefulWidget {
  const ConnectBankScreen({super.key});

  @override
  State<ConnectBankScreen> createState() => _ConnectBankScreenState();
}

class _ConnectBankScreenState extends State<ConnectBankScreen> {
  final PluggyService pluggyService = PluggyService();

  String? connectToken;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarToken();
  }

  Future<void> carregarToken() async {
    setState(() {
      connectToken = null;
      erro = null;
    });

    try {
      debugPrint('Buscando connect token...');
      final token = await pluggyService
          .buscarConnectToken()
          .timeout(const Duration(seconds: 15));

      if (!mounted) return;

      if (token == null || token.isEmpty) {
        debugPrint('buscarConnectToken retornou null/vazio');
        setState(() => erro = 'O servidor não devolveu o token de conexão.');
        return;
      }

      debugPrint('Connect token recebido.');
      setState(() => connectToken = token);
    } catch (e, s) {
      debugPrint('Erro ao buscar connect token: $e\n$s');
      if (!mounted) return;
      setState(() => erro = 'Não foi possível falar com o servidor.\n$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Erro: mostra mensagem e botão para tentar de novo
    if (erro != null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Conectar banco")),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(erro!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: carregarToken,
                  child: const Text('Tentar de novo'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Carregando
    if (connectToken == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Conectar banco")),
      body: PluggyConnect(
        connectToken: connectToken!,
        includeSandbox: true,
        onSuccess: (item) {
          debugPrint('ITEM CONECTADO: $item');
          salvar(item);
        },
        onError: (error) {
          debugPrint('ERRO PLUGGY: $error');
        },
      ),
    );
  }

  Future<void> salvar(dynamic item) async {
    try {
      final sucesso = await pluggyService.salvarItem(item);

      if (!mounted) return;

      if (sucesso) {
        debugPrint('Item salvo com sucesso!');
        Navigator.pop(context, true);
      } else {
        debugPrint('Erro ao salvar item');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível salvar o banco.')),
        );
      }
    } catch (e) {
      debugPrint('Erro ao salvar item: $e');
    }
  }
}