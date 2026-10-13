import 'package:flutter/material.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import 'RiveNavIcon.dart';

class CustomBottomNavigation extends StatelessWidget {

  final int selectedIndex;
  final Function(int) onTap;

  const CustomBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  Widget _buildItem({

    required String text,
    required int index,
    required RiveIcon riveIcon,

  }) {

    final bool selected = selectedIndex == index;

    return Expanded(

      child: InkWell(

        onTap: (){
          onTap(index);
        },

        child: Padding(

          padding: const EdgeInsets.symmetric(vertical: 15),

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              Text(

                text,

                style: TextStyle(

                  fontWeight:
                      selected
                          ? FontWeight.bold
                          : FontWeight.normal,

                ),

                textAlign: TextAlign.center,

              ),

              const SizedBox(height: 6),

              RiveNavIcon(
                riveIcon: riveIcon,
                selected: selected,
                width: 24,
                height: 24,
                color: Colors.black,
                strokeWidth: 3,
              ),

            ],

          ),

        ),

      ),

    );

  }

  @override
  Widget build(BuildContext context) {

    return SafeArea(

      child: Container(

        child: Row(

          children: [

            _buildItem(
              text: "Análise\nde renda",
              index: 0,
              riveIcon: RiveIcon.search,
            ),

            _buildItem(
              text: "Menu\nPrincipal",
              index: 1,
              riveIcon: RiveIcon.home2,
            ),

            _buildItem(
              text: "Ritmo\nde gastos",
              index: 2,
              riveIcon: RiveIcon.sound,
            ),

          ],

        ),

      ),

    );

  }

}