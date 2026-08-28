import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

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
            ),

            _buildItem(
              text: "Menu\nPrincipal",
              index: 1,
            ),

            _buildItem(
              text: "Ritmo\nde gastos",
              index: 2,
            ),

          ],

        ),

      ),

    );

  }

}