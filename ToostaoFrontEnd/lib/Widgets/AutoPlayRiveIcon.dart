import 'package:flutter/material.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';

/// Ícone Rive que liga o parâmetro "active" assim que o arquivo .riv carrega
/// e desliga de novo depois de [playDuration] — reproduzindo exatamente o
/// mesmo comportamento que o pacote usa no toque (rive_icon_widget.dart /
/// rive_animated_icon.dart), só que disparado sozinho, sem precisar de toque.
///
/// Compartilhado entre HomePage e CustomAppBar (e qualquer outro lugar que
/// precisar de um ícone Rive que só toca uma vez, na entrada da tela).
class AutoPlayRiveIcon extends StatefulWidget {
  const AutoPlayRiveIcon({
    super.key,
    required this.riveIcon,
    this.width = 24,
    this.height = 24,
    this.color = Colors.black,
    this.strokeWidth = 3,
    this.playDuration = const Duration(seconds: 1),
  });

  final RiveIcon riveIcon;
  final double width;
  final double height;
  final Color color;
  final double strokeWidth;
  final Duration playDuration;

  @override
  State<AutoPlayRiveIcon> createState() => _AutoPlayRiveIconState();
}

class _AutoPlayRiveIconState extends State<AutoPlayRiveIcon> {
  late final RiveAsset _icon;

  @override
  void initState() {
    super.initState();
    _icon = widget.riveIcon.getRiveAsset();
    _waitLoadThenSchedule();
  }

  /// [viewModelInstance] só existe depois que o RiveIconWidget termina de
  /// carregar o .riv de verdade (pode levar mais de 1s num emulador, ainda
  /// mais na primeira vez). Por isso esperamos ele aparecer antes de contar
  /// o tempo de exibição — em vez de confiar num delay fixo que pode disparar
  /// cedo demais.
  Future<void> _waitLoadThenSchedule() async {
    while (mounted && _icon.viewModelInstance == null) {
      await Future.delayed(const Duration(milliseconds: 50));
    }
    if (!mounted) return;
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
        loopAnimation: true, // liga o "active" assim que o .riv carrega
      ),
      icon: _icon,
    );
  }
}