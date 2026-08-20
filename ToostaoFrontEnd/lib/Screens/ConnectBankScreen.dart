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

  @override
  void initState() {
    super.initState();
    carregarToken();
  }

  Future<void> carregarToken() async {
    final token = await pluggyService.buscarConnectToken();

    if (token != null) {
      setState(() {
        connectToken = token;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (connectToken == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Conectar banco")),

      body: PluggyConnect(
        connectToken: connectToken!,
        includeSandbox: true, // <- adiciona essa linha

        onSuccess: (item) {
          print("ITEM CONECTADO:");
          print(item);

          salvar(item);
        },

        onError: (error) {
          print("ERRO PLUGGY:");
          print(error);
        },
      ),
    );
  }

  Future<void> salvar(dynamic item) async {
    final sucesso = await pluggyService.salvarItem(item);

    if (sucesso) {
      print("Item salvo com sucesso!");
      Navigator.pop(context, true);
    } else {
      print("Erro ao salvar item");
    }
  }
}
