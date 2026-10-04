import 'package:flutter/material.dart';
import 'package:rive_animated_icon/rive_animated_icon.dart';
import '../Constants/TextStyles.dart';
import 'AutoPlayRiveIcon.dart';

class CustomAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final String title;
  final VoidCallback onProfilePressed;
  final VoidCallback? onSettingsPressed;

  const CustomAppBar({
    super.key,
    required this.title,
    required this.onProfilePressed,
    this.onSettingsPressed,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title, style: AppTextStyles.subtitle2),
      centerTitle: true,
      leading: IconButton(
        icon: const AutoPlayRiveIcon(
          riveIcon: RiveIcon.profile,
          width: 24,
          height: 24,
          color: Colors.black,
          strokeWidth: 3,
        ),
        onPressed: onProfilePressed,
      ),
      actions: [
        if(onSettingsPressed != null)
        IconButton(
          icon: const Icon(Icons.settings),
          onPressed: onSettingsPressed,
        ),
      ],
    );
  }
}