import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Models/CardModel.dart';

/// Tela aberta via Navigator.push — tem botão de voltar próprio.
/// Devolve um CardModel via Navigator.pop quando o usuário salva.
class NewCardScreen extends StatefulWidget {
  const NewCardScreen({super.key});

  @override
  State<NewCardScreen> createState() => _NewCardScreenState();
}

class _NewCardScreenState extends State<NewCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeC = TextEditingController();
  final _final4C = TextEditingController();
  final _limiteC = TextEditingController();
  final _utilizadoC = TextEditingController(text: '0');
  final _vencC = TextEditingController();
  String _tipo = 'Crédito';
  bool _faturaFechada = false;

  @override
  void dispose() {
    _nomeC.dispose();
    _final4C.dispose();
    _limiteC.dispose();
    _utilizadoC.dispose();
    _vencC.dispose();
    super.dispose();
  }

  double _parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.')) ?? 0;

  InputDecoration _decoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(
        color: ColorWhite.withOpacity(0.7),
        fontSize: 13,
      ),
      counterText: '',
      filled: true,
      fillColor: ColorWhite.withOpacity(0.12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: ColorWhite.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: ColorWhite.withOpacity(0.8)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.orangeAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.orangeAccent),
      ),
      errorStyle: GoogleFonts.poppins(color: Colors.orangeAccent, fontSize: 11),
    );
  }

  TextStyle get _textStyle =>
      GoogleFonts.poppins(color: ColorWhite, fontSize: 14);

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      CardModel(
        nome: _nomeC.text.trim(),
        tipo: _tipo,
        final4: _final4C.text,
        ano: DateTime.now().year,
        limite: _parse(_limiteC.text),
        utilizado: _parse(_utilizadoC.text),
        diaVencimento: int.parse(_vencC.text),
        faturaFechada: _faturaFechada,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ColorWhite),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Novo cartão',
          style: GoogleFonts.poppins(
            color: ColorWhite,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _nomeC,
                style: _textStyle,
                decoration: _decoration('Nome do cartão'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                value: _tipo,
                dropdownColor: ColorGreblu,
                style: _textStyle,
                iconEnabledColor: ColorWhite,
                decoration: _decoration('Tipo'),
                items: const [
                  DropdownMenuItem(value: 'Crédito', child: Text('Crédito')),
                  DropdownMenuItem(value: 'Débito', child: Text('Débito')),
                ],
                onChanged: (v) => setState(() => _tipo = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _final4C,
                style: _textStyle,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: _decoration('Últimos 4 dígitos'),
                validator: (v) => (v == null || v.length != 4)
                    ? 'Informe os 4 últimos dígitos'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _limiteC,
                style: _textStyle,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoration('Limite (R\$)'),
                validator: (v) =>
                    _parse(v ?? '') <= 0 ? 'Informe o limite' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _utilizadoC,
                style: _textStyle,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoration('Valor utilizado (R\$)'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _vencC,
                style: _textStyle,
                keyboardType: TextInputType.number,
                decoration: _decoration('Dia do vencimento (1-31)'),
                validator: (v) {
                  final d = int.tryParse(v ?? '');
                  return (d == null || d < 1 || d > 31) ? 'Dia inválido' : null;
                },
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _salvar,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: ColorWhite.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ColorWhite.withOpacity(0.6)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'Salvar cartão',
                    style: GoogleFonts.poppins(
                      color: ColorWhite,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}