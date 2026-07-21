import 'package:flutter/material.dart';
import '../Constants/Colors.dart';
import '../Constants/TextStyles.dart';

class ProfileHeader extends StatelessWidget {

  final String usuario;
  final String email;

  const ProfileHeader({
    super.key,
    required this.usuario,
    required this.email
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const CircleAvatar(
          radius: 50,
          child: Icon(Icons.person, size: 50),
        ),

        const SizedBox(height: 10),

        Text(
          usuario,
          style: AppTextStyles.title1,
        ),

        Text(
          email,
          style: AppTextStyles.text1,
        ),
      ],
    );
  }
} 

