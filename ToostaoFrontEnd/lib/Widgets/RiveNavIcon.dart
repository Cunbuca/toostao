import 'package:flutter/material.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';

/// Ícone Rive que toca a animação toda vez que [selected] passa a ser
/// verdadeiro — inclusive se já nascer selecionado. Feito para abas de
/// navegação, onde a animação deve repetir a cada troca de aba (diferente
/// do [AutoPlayRiveIcon], que toca só uma vez, na criação da tela).
class RiveNavIcon extends StatefulWidget {
  const RiveNavIcon({
    super.key,
    required this.riveIcon,
    required this.selected,
    this.width = 24,
    this.height = 24,
    this.color = Colors.black,
    this.strokeWidth = 3,
    this.playDuration = const Duration(seconds: 1),
  });

  final RiveIcon riveIcon;
  final bool selected;
  final double width;
  final double height;
  final Color color;
  final double strokeWidth;
  final Duration playDuration;

  @override
  State<RiveNavIcon> createState() => _RiveNavIconState();
}

class _RiveNavIconState extends State<RiveNavIcon> {
  late final RiveAsset _icon;

  @override
  void initState() {
    super.initState();
    _icon = widget.riveIcon.getRiveAsset();
    if (widget.selected) {
      _tocarAssimQueCarregar();
    }
  }

  @override
  void didUpdateWidget(covariant RiveNavIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Dispara de novo só na transição não-selecionado -> selecionado,
    // não em todo rebuild (senão tocaria sem parar enquanto a aba fica ativa).
    if (widget.selected && !oldWidget.selected) {
      _tocarAssimQueCarregar();
    }
  }

  /// Espera o .riv terminar de carregar (viewModelInstance só existe depois
  /// disso) antes de ligar o "active" — evita ligar/desligar cedo demais.
  Future<void> _tocarAssimQueCarregar() async {
    while (mounted && _icon.viewModelInstance == null) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    if (!mounted) return;
    _icon.viewModelInstance?.boolean('active')?.value = true;
    await Future.delayed(widget.playDuration);
    if (mounted) {
      _icon.viewModelInstance?.boolean('active')?.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RiveIconWidget(
      widget: RiveAnimatedIcon(
        riveIcon: widget.riveIcon,
        width: widget.width,
        height: widget.height,
        color: widget.color,
        strokeWidth: widget.strokeWidth,
        // false: quem liga/desliga o "active" aqui é a gente, na transição
        // de seleção — não o carregamento do arquivo.
        loopAnimation: false,
      ),
      icon: _icon,
    );
  }
}
