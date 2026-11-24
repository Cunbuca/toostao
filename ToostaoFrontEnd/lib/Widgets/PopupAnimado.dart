import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

/// Abre um pop-up que sobe (com fade) ao abrir e desce ao fechar.
/// Use no lugar do showDialog.
Future<T?> mostrarPopupAnimado<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (dialogContext, _, __) => builder(dialogContext),
    transitionBuilder: (context, animation, _, child) {
      final curva = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic, // subida
        reverseCurve: Curves.easeInCubic, // descida
      );

      return FadeTransition(
        opacity: curva,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.2), // começa mais embaixo
            end: Offset.zero,
          ).animate(curva),
          child: child,
        ),
      );
    },
  );
}

/// Texto padrão dentro dos pop-ups (preto).
TextStyle get estiloTextoPopup =>
    AppTextStyles.text1.copyWith(color: Colors.black);

/// Pop-up com fundo branco, título verde e texto preto.
class PopupBranco extends StatelessWidget {
  final String titulo;
  final List<Widget> children;

  const PopupBranco({
    super.key,
    required this.titulo,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        titulo,
        style: AppTextStyles.subtitle2.copyWith(color: ColorGreblu),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            'Fechar',
            style: GoogleFonts.poppins(
              color: ColorGreblu,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// Caixa interna dos pop-ups (no lugar do GlassCard, que some no fundo branco).
class CaixaPopup extends StatelessWidget {
  final Widget child;

  const CaixaPopup({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ColorGreblu.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ColorGreblu.withValues(alpha: 0.35)),
      ),
      child: child,
    );
  }
}