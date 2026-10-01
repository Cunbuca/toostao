import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';
import '../Widgets/GlassCard.dart';

/// TELA "NOVA CONTA CORRENTE"
/// Formulário para cadastrar uma conta bancária manualmente.
/// Ao concluir, retorna um Map com os dados pra ExpenseScreen adicionar
/// na lista de contas (via Navigator.pop(context, dados)).
class NewBankAccountScreen extends StatefulWidget {
  const NewBankAccountScreen({super.key});

  @override
  State<NewBankAccountScreen> createState() => _NewBankAccountScreenState();
}

class _NewBankAccountScreenState extends State<NewBankAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  final _cnpjController = TextEditingController();
  final _agenciaController = TextEditingController();
  final _contaController = TextEditingController();
  final _cpfCoTitularController = TextEditingController();

  // 'individual' ou 'conjunta'
  String _titularidade = 'individual';

  @override
  void dispose() {
    _cnpjController.dispose();
    _agenciaController.dispose();
    _contaController.dispose();
    _cpfCoTitularController.dispose();
    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final novaConta = {
      'banco': 'Banco cadastrado', // TODO: buscar nome do banco a partir do CNPJ
      'tipo': _titularidade == 'conjunta'
          ? 'Conta Corrente Conjunta'
          : 'Conta Corrente',
      'valor': 'R\$ 0.00',
      'cnpj': _cnpjController.text,
      'agencia': _agenciaController.text,
      'conta': _contaController.text,
      if (_titularidade == 'conjunta')
        'cpfCoTitular': _cpfCoTitularController.text,
    };

    Navigator.pop(context, novaConta);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorGreblu,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                const SizedBox(height: 12),

                // BOTÃO VOLTAR — mesmo padrão da ProfileScreen
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back, color: ColorWhite),
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ),
                const SizedBox(height: 12),

                Text(
                  'Nova conta corrente',
                  style: GoogleFonts.poppins(
                    color: ColorWhite,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('CNPJ da instituição financeira'),
                      _buildTextField(
                        controller: _cnpjController,
                        hint: '00.000.000/0000-00',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Informe o CNPJ do banco';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildLabel('Número da agência (sem dígito)'),
                      _buildTextField(
                        controller: _agenciaController,
                        hint: '0000',
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Informe a agência';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildLabel('Número da conta corrente (com dígito)'),
                      _buildTextField(
                        controller: _contaController,
                        hint: '00000-0',
                        keyboardType: TextInputType.text,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Informe o número da conta';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildLabel('Titularidade'),
                      const SizedBox(height: 4),
                      _buildTitularidadeSelector(),

                      if (_titularidade == 'conjunta') ...[
                        const SizedBox(height: 16),
                        _buildLabel('CPF do co-titular'),
                        _buildTextField(
                          controller: _cpfCoTitularController,
                          hint: '000.000.000-00',
                          keyboardType: TextInputType.number,
                          validator: (v) {
                            if (_titularidade == 'conjunta' &&
                                (v == null || v.trim().isEmpty)) {
                              return 'Informe o CPF do co-titular';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                GestureDetector(
                  onTap: _salvar,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: ColorWhite,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Adicionar conta',
                        style: GoogleFonts.poppins(
                          color: ColorGreblu,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          color: ColorWhite.withOpacity(0.7),
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.poppins(color: ColorWhite),
      cursorColor: ColorWhite,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(color: ColorWhite.withOpacity(0.35)),
        filled: true,
        fillColor: ColorWhite.withOpacity(0.08),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        errorStyle: GoogleFonts.poppins(color: Colors.redAccent, fontSize: 11),
      ),
    );
  }

  Widget _buildTitularidadeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildTitularidadeOption(
            label: 'Individual',
            value: 'individual',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildTitularidadeOption(
            label: 'Conjunta',
            value: 'conjunta',
          ),
        ),
      ],
    );
  }

  Widget _buildTitularidadeOption({
    required String label,
    required String value,
  }) {
    final isSelected = _titularidade == value;
    return GestureDetector(
      onTap: () => setState(() => _titularidade = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? ColorWhite.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? ColorWhite
                : ColorWhite.withOpacity(0.3),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: ColorWhite,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}