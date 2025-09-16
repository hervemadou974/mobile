import 'package:flutter/material.dart';

class SocialButtons extends StatelessWidget {
  const SocialButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        _CircleIcon(
          icon: Icons.sports_basketball, // Dribbble
          color: Color(0xFFEA4C89),
        ),
        SizedBox(width: 16),
        _CircleIcon(
          icon: Icons.design_services, // Behance
          color: Color(0xFF1769FF),
        ),
        SizedBox(width: 16),
        _CircleIcon(
          icon: Icons.camera_alt, // Instagram
          color: Color(0xFFE4405F),
        ),
        SizedBox(width: 16),
        _CircleIcon(
          icon: Icons.business, // LinkedIn
          color: Color(0xFF0077B5),
        ),
      ],
    );
  }
}

class _CircleIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _CircleIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: color.withOpacity(0.1), // fond clair
      child: Icon(icon, color: color, size: 20),
    );
  }
}
